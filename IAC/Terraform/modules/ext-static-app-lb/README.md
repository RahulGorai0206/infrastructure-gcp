# External Static App Load Balancer Module

This Terraform module creates a Google Cloud External HTTPS Load Balancer specifically designed for hosting multiple static web applications from Google Cloud Storage (GCS) buckets with hostname-based routing.

## Features

- **Hostname-based routing**: Each hostname routes all paths to its own GCS bucket
- **Automatic HTTPS**: Google-managed SSL certificates via Certificate Manager with DNS validation
- **CDN enabled**: Built-in Cloud CDN for global content delivery with configurable policies
- **HTTP to HTTPS redirect**: Automatic redirection from HTTP (port 80) to HTTPS (port 443)
- **Cloudflare integration**: Automatic DNS record creation and certificate validation
- **Security headers**: Default security headers (X-Frame-Options, CSP, etc.) with override capability
- **Wildcard routing**: All paths under a hostname route to the same bucket (perfect for SPAs)
- **Shared infrastructure**: One load balancer can host multiple static apps cost-effectively

## Architecture

```
                              ┌─────────────────┐
                              │   Cloudflare    │
                              │   DNS & Proxy   │
                              └────────┬────────┘
                                       │
                              ┌────────▼────────┐
                              │  Global IP      │
                              │  (Static)       │
                              └────────┬────────┘
                                       │
                         ┌─────────────┴─────────────┐
                         │                           │
                ┌────────▼────────┐       ┌──────────▼─────────┐
                │ HTTP Proxy      │       │ HTTPS Proxy        │
                │ (Port 80)       │       │ (Port 443)         │
                │ → Redirect      │       │ + SSL Certificate  │
                └─────────────────┘       └──────────┬─────────┘
                                                     │
                                          ┌──────────▼────────┐
                                          │   URL Map         │
                                          │ (Hostname Rules)  │
                                          └──────────┬────────┘
                                                     │
                    ┌────────────────────────────────┼────────────────────┐
                    │                                │                    │
           ┌────────▼────────┐              ┌────────▼────────┐  ┌───────▼────────┐
           │ app1.domain.com │              │ app2.domain.com │  │ app3.domain.com│
           │ → GCS Bucket 1  │              │ → GCS Bucket 2  │  │ → GCS Bucket 3 │
           │   (with CDN)    │              │   (with CDN)    │  │   (with CDN)   │
           └─────────────────┘              └─────────────────┘  └────────────────┘
```

## Prerequisites

1. **GCS Buckets**: Create your GCS buckets and upload static content before using this module
2. **Cloudflare Account**: Domain must be managed in Cloudflare
3. **Cloudflare API Token**: Stored in Google Secret Manager with DNS edit permissions
4. **Shared VPC** (optional): Module supports both standalone and Shared VPC setups
5. **GCP APIs Enabled**:
   - Compute Engine API (`compute.googleapis.com`)
   - Certificate Manager API (`certificatemanager.googleapis.com`)
   - Cloud CDN API (included in Compute Engine API)

## Usage

### Basic Example - Multiple Static Apps

```hcl
module "static_apps_lb" {
  source = "../../../../modules/ext-static-app-lb"

  host_project_id    = "my-host-project"
  service_project_id = "my-service-project"

  # Define hostname to bucket mappings
  hostname_bucket_map = {
    "dashboard.example.com" = {
      gcs_bucket_name = "dashboard-ui-bucket"
      description     = "Dashboard UI"
    }
    "admin.example.com" = {
      gcs_bucket_name = "admin-panel-bucket"
      description     = "Admin Panel"
    }
    "docs.example.com" = {
      gcs_bucket_name = "documentation-bucket"
      description     = "Documentation Site"
    }
  }

  # All hostnames that need certificates
  domains = [
    "dashboard.example.com",
    "admin.example.com",
    "docs.example.com"
  ]

  # Resource naming
  address_name            = "static-apps-lb-ip"
  certificate_name        = "static-apps-cert"
  url_map_name            = "static-apps-url-map"
  target_https_proxy_name = "static-apps-https-proxy"
  forwarding_rule_name    = "static-apps-forwarding-rule"

  # Cloudflare configuration
  cloudflare_zone_id               = "your-zone-id"
  cloudflare_api_token_secret_name = "cloudflare-api-token"
  certificate_location             = "global"

  # Enable HTTP to HTTPS redirect (default: true)
  enable_http_redirect = true
}
```

### Advanced Example - Custom CDN Policy

```hcl
module "static_apps_lb" {
  source = "../../../../modules/ext-static-app-lb"

  host_project_id    = "my-host-project"
  service_project_id = "my-service-project"

  hostname_bucket_map = {
    "app.example.com" = {
      gcs_bucket_name  = "app-static-files"
      description      = "Main Application"
      compression_mode = "AUTOMATIC"

      # Custom security headers
      custom_response_headers = [
        "X-Frame-Options: DENY",
        "X-Content-Type-Options: nosniff",
        "Content-Security-Policy: default-src 'self'",
        "Strict-Transport-Security: max-age=31536000; includeSubDomains"
      ]

      # Custom CDN policy with longer TTLs
      cdn_policy = {
        cache_mode                   = "CACHE_ALL_STATIC"
        client_ttl                   = 7200
        default_ttl                  = 7200
        max_ttl                      = 172800
        negative_caching             = true
        serve_while_stale            = 86400
        signed_url_cache_max_age_sec = 0
        request_coalescing           = true
      }
    }
  }

  domains                          = ["app.example.com"]
  address_name                     = "app-lb-ip"
  certificate_name                 = "app-cert"
  url_map_name                     = "app-url-map"
  target_https_proxy_name          = "app-https-proxy"
  forwarding_rule_name             = "app-forwarding-rule"
  cloudflare_zone_id               = "your-zone-id"
  cloudflare_api_token_secret_name = "cloudflare-api-token"
}
```

### Typical Project Structure

For a shared load balancer per environment:

```
IAC/Terraform/env/
├── dev/
│   └── apps/
│       └── static-apps/
│           ├── main.tf
│           ├── terraform.tfvars
│           ├── variables.tf
│           ├── outputs.tf
│           ├── backend.tf
│           └── providers.tf
├── prod-us/
│   └── apps/
│       └── static-apps/
│           └── ...
└── prod-eu/
    └── apps/
        └── static-apps/
            └── ...
```

## GCS Bucket Setup

Your GCS buckets should be created before deploying this module. The module will automatically configure the necessary permissions and CORS settings.

### 1. Create and Configure Bucket

```bash
# Create bucket
gsutil mb -p your-project -c STANDARD -l us-east4 gs://your-bucket-name

# Enable website configuration (optional - for index.html and 404 handling)
gsutil web set -m index.html -e 404.html gs://your-bucket-name
```

**Note**: Backend buckets access GCS buckets directly without requiring public IAM grants (default behavior).

- `enable_public_access = false` (default) - Backend buckets access private buckets directly
- `enable_public_access = true` - Grants `allUsers:objectViewer` (requires organization policy approval)

**CORS Configuration**: CORS must be configured in the bucket definition itself (where the bucket is created), not in this module. Add a `cors` block to your bucket configuration:

```hcl
cors = [
  {
    origin          = ["*"]
    method          = ["GET"]
    response_header = ["Content-Type", "ETag"]
    max_age_seconds = 3000
  }
]
```

### 2. Upload Static Files

```bash
# Upload your built static files
gsutil -m cp -r ./build/* gs://your-bucket-name/

# Optionally set cache control headers
gsutil -m setmeta -h "Cache-Control:public, max-age=3600" gs://your-bucket-name/**/*.html
gsutil -m setmeta -h "Cache-Control:public, max-age=31536000" gs://your-bucket-name/**/*.{js,css,png,jpg}
```

### 3. Bucket Structure for SPAs

For Single Page Applications (React, Vue, Angular):

```
gs://your-bucket-name/
├── index.html          # Main entry point
├── 404.html            # SPA fallback (should also serve index.html content)
├── favicon.ico
├── static/
│   ├── css/
│   │   └── main.abc123.css
│   └── js/
│       └── main.abc123.js
└── assets/
    └── images/
```

**Important for SPAs**: Configure your bucket's `404.html` to return the same content as `index.html` so client-side routing works.

## Routing Behavior

### Hostname-Based Routing

- Each hostname is mapped to a dedicated GCS bucket
- All paths under a hostname route to the same bucket
- Wildcard path matching: `/**` catches everything

**Examples:**
- `dashboard.example.com/` → Bucket 1 → `/index.html`
- `dashboard.example.com/about` → Bucket 1 → `/about/index.html` or `/about.html`
- `dashboard.example.com/assets/logo.png` → Bucket 1 → `/assets/logo.png`
- `admin.example.com/` → Bucket 2 → `/index.html`
- `admin.example.com/users` → Bucket 2 → `/users/index.html` or `/users.html`

### Single Page Apps (SPAs)

For SPAs with client-side routing:

1. **Option A**: Configure bucket's custom 404 page to return `index.html`
   ```bash
   gsutil web set -m index.html -e index.html gs://your-bucket-name
   ```

2. **Option B**: Upload `404.html` with same content as `index.html`
   ```bash
   cp build/index.html build/404.html
   gsutil cp build/404.html gs://your-bucket-name/
   ```

This ensures routes like `/about`, `/users/123` work correctly.

### Query String Handling

**Important**: Google Cloud Storage does not support query parameters and returns "Unsupported query parameter" errors when they are present.

To handle query strings for SPAs that use them for client-side routing (e.g., `?location=1234`, `?tab=settings`):

1. **Query strings are stripped in Cloudflare** before reaching GCS
2. **Client-side JavaScript can still access them** via `window.location.search`
3. **You must configure Cloudflare URL rewrite rules** for each domain

**Example flow:**
- Browser navigates to: `https://arrivals.rahuldev.co/?location=1234`
- Cloudflare strips query: `https://arrivals.rahuldev.co/` → GCS
- Browser still sees: `https://arrivals.rahuldev.co/?location=1234`
- JavaScript accesses: `window.location.search` returns `"?location=1234"`

## SSL Certificate Management

### Automatic Provisioning

- **Type**: Google-managed SSL certificates
- **Validation**: DNS validation via Cloudflare
- **Lifecycle**: `prevent_destroy = true` to avoid accidental deletion
- **Coverage**: Single certificate covers all specified domains (up to 100 domains)

### Provisioning Time

- Initial certificate provisioning: **10-60 minutes**
- DNS validation records are automatically created in Cloudflare
- Certificate status can be checked in GCP Console → Certificate Manager

### Certificate Renewal

- Certificates auto-renew before expiration
- No manual intervention required
- Renewal happens ~30 days before expiry

## CDN Configuration

### Default CDN Policy

```hcl
cdn_policy = {
  cache_mode                   = "CACHE_ALL_STATIC"
  client_ttl                   = 3600      # 1 hour
  default_ttl                  = 3600      # 1 hour
  max_ttl                      = 86400     # 24 hours
  negative_caching             = true      # Cache 404s
  serve_while_stale            = 86400     # Serve stale content if origin down
  signed_url_cache_max_age_sec = 0         # No signed URL caching
  request_coalescing           = true      # Combine duplicate requests
}
```

### Cache Invalidation

When you update bucket contents:

```bash
# Option 1: Wait for TTL expiration (up to max_ttl)

# Option 2: Use cache-busting query parameters
# Build process adds hash to filenames: main.abc123.js

# Option 3: Invalidate CDN cache (requires gcloud)
gcloud compute url-maps invalidate-cdn-cache URL_MAP_NAME \
    --path "/*" \
    --project PROJECT_ID
```

### Compression

- **Default**: `AUTOMATIC` - Brotli compression preferred, falls back to gzip
- Applies to text-based content (HTML, CSS, JS, JSON, etc.)
- Binary content (images, videos) not compressed

## Security Headers

### Default Headers

The module automatically adds these security headers to all responses:

```
X-Frame-Options: DENY
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
Referrer-Policy: strict-origin-when-cross-origin
```

### Custom Headers

Override per hostname:

```hcl
hostname_bucket_map = {
  "app.example.com" = {
    gcs_bucket_name = "app-bucket"
    custom_response_headers = [
      "X-Frame-Options: SAMEORIGIN",
      "Content-Security-Policy: default-src 'self'; script-src 'self' 'unsafe-inline'",
      "Strict-Transport-Security: max-age=31536000; includeSubDomains; preload",
      "Permissions-Policy: geolocation=(), microphone=(), camera=()"
    ]
  }
}
```

### Disable Default Headers

To use only your custom headers:

```hcl
hostname_bucket_map = {
  "app.example.com" = {
    gcs_bucket_name         = "app-bucket"
    custom_response_headers = ["X-Custom-Header: value"]
  }
}
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | The project ID of the host project in a Shared VPC setup | `string` | n/a | yes |
| `service_project_id` | The project ID of the service project where backends reside | `string` | n/a | yes |
| `domains` | List of domain names for the load balancer's certificate | `list(string)` | n/a | yes |
| `hostname_bucket_map` | Map of hostnames to their GCS bucket configurations | `map(object)` | n/a | yes |
| `address_name` | Name for the global IP address resource | `string` | n/a | yes |
| `certificate_name` | Name for the certificate manager certificate | `string` | n/a | yes |
| `url_map_name` | Name for the URL map resource | `string` | n/a | yes |
| `target_https_proxy_name` | Name for the HTTPS proxy resource | `string` | n/a | yes |
| `forwarding_rule_name` | Name for the forwarding rule resource | `string` | n/a | yes |
| `cloudflare_zone_id` | The Zone ID of the domain in Cloudflare | `string` | n/a | yes |
| `cloudflare_api_token_secret_name` | Name of the secret containing Cloudflare API token | `string` | n/a | yes |
| `certificate_location` | GCP region for Certificate Manager resources | `string` | `"global"` | no |
| `certificate_description` | Description for the managed SSL certificate | `string` | `"Google-managed certificate for the load balancer."` | no |
| `default_custom_response_headers` | Default security headers to add to all backends | `list(string)` | See above | no |
| `enable_http_redirect` | Enable HTTP to HTTPS redirect on port 80 | `bool` | `true` | no |
| `enable_public_access` | Grant public read access (allUsers:objectViewer) to all buckets | `bool` | `false` | no |

### hostname_bucket_map Object Structure

```hcl
{
  gcs_bucket_name         = string          # Required: GCS bucket name
  backend_bucket_name     = string          # Optional: Custom backend bucket name (defaults to "backend-{hostname}")
  description             = string          # Optional: Backend bucket description
  compression_mode        = string          # Optional: "AUTOMATIC" or "DISABLED"
  custom_response_headers = list(string)    # Optional: Custom headers
  cdn_policy = object({                     # Optional: CDN configuration
    cache_mode                   = string   # "CACHE_ALL_STATIC" or "FORCE_CACHE_ALL"
    client_ttl                   = number   # Client cache TTL in seconds
    default_ttl                  = number   # Default CDN TTL in seconds
    max_ttl                      = number   # Maximum CDN TTL in seconds
    negative_caching             = bool     # Cache negative responses
    serve_while_stale            = number   # Serve stale content duration
    signed_url_cache_max_age_sec = number   # Signed URL cache duration
    request_coalescing           = bool     # Combine duplicate requests
  })
}
```

**Naming Convention**: For consistency, use the pattern `{env}-{app-name}-backend-bucket` for `backend_bucket_name` (e.g., `dev-arrival-display-backend-bucket`). If not specified, defaults to `backend-{hostname-with-dashes}`.

## Outputs

| Name | Description |
|------|-------------|
| `load_balancer_ip_address` | The static IP address of the load balancer |
| `backend_bucket_ids` | Map of hostnames to their backend bucket IDs |
| `certificate_id` | The ID of the managed SSL certificate |
| `url_map_id` | The ID of the URL map |
| `hostnames` | List of configured hostnames |
| `cloudflare_dns_records` | Map of Cloudflare DNS records created |

## Troubleshooting

### Certificate Not Provisioning

**Symptoms**: Certificate stuck in "PROVISIONING" state

**Solutions**:
1. Check DNS records are created correctly in Cloudflare
2. Verify API token has `Zone:DNS:Edit` permissions
3. Wait up to 60 minutes for Google to validate
4. Check Certificate Manager in GCP Console for errors
5. Ensure domains are properly delegated to Cloudflare

### 403 Forbidden Errors

**Symptoms**: Load balancer returns 403 errors when accessing content

**Solutions**:
1. Verify `enable_public_access = true` in your module configuration (it's the default)
2. Check bucket IAM permissions: `gsutil iam get gs://your-bucket-name`
3. Ensure the Terraform apply completed successfully and created the IAM binding
4. If managing IAM separately, manually grant: `gsutil iam ch allUsers:objectViewer gs://your-bucket-name`

### 404 Errors

**Symptoms**: Pages return 404 errors

**Solutions**:
1. Verify bucket contents: `gsutil ls -r gs://your-bucket-name`
2. Ensure files exist at requested paths
3. For SPAs, verify `404.html` configuration
4. Check file naming (case-sensitive)

### Cache Issues

**Symptoms**: Updates not reflected on site

**Solutions**:
1. Wait for TTL expiration (check `max_ttl` setting)
2. Use cache-busting techniques (filename hashing)
3. Invalidate CDN cache manually
4. Test with `curl` or browser dev tools in incognito
5. Check `Cache-Control` headers on objects

### Mixed Content Warnings

**Symptoms**: Browser warns about mixed HTTP/HTTPS content

**Solutions**:
1. Ensure all resources use HTTPS or protocol-relative URLs
2. Update hardcoded HTTP URLs in HTML/CSS/JS
3. Use CSP headers to enforce HTTPS
4. Check third-party resources

### Slow First Load

**Symptoms**: Initial page load is slow

**Reasons & Solutions**:
1. **CDN cold start**: First request populates CDN cache
2. **Cloudflare proxy**: Traffic goes through Cloudflare (adds latency but provides DDoS protection)
3. **Optimize assets**: Minimize, compress, lazy-load
4. **Increase TTLs**: Longer cache times improve subsequent loads

## Cost Considerations

### Pricing Factors

1. **Load Balancer**: ~$18/month base + $0.025 per GB processed
2. **Global IP Address**: $0.01/hour (~$7.30/month) per address
3. **CDN (Cloud CDN)**: $0.02-$0.08 per GB (varies by region)
4. **Certificate Manager**: Free for Google-managed certificates
5. **GCS Storage**: ~$0.020 per GB-month (Standard storage)
6. **GCS Egress**: First 1 GB free, then $0.12 per GB to internet (but CDN caching reduces this)

### Cost Optimization

- **Share load balancer**: One LB for multiple apps (recommended)
- **Optimize assets**: Smaller files = less egress/CDN costs
- **Longer TTLs**: Reduce origin fetches
- **Cloudflare proxy enabled**: Cloudflare caches content, reducing GCP egress

### Example Monthly Cost

For 3 apps on shared LB with 100 GB total traffic:
- Load Balancer: $18 + (100 × $0.025) = $20.50
- Global IP: $7.30
- CDN: 100 × $0.04 = $4.00 (with caching)
- Storage (50 GB): $1.00
- **Total**: ~$33/month

## Limitations

1. **Hostname-based only**: No path-based routing within a hostname (all paths → same bucket)
2. **Static content only**: No dynamic server-side processing
3. **Cloudflare required**: DNS management must be in Cloudflare
4. **HTTPS enforced**: HTTP automatically redirects (can be disabled)
5. **Certificate limit**: Max 100 domains per certificate
6. **No custom error pages**: Backend bucket doesn't support custom LB-level error pages

## Naming Conventions

Follow these patterns for resource names:

- **Backend buckets**: `{env}-{app-name}-backend-bucket` (e.g., `dev-arrival-display-backend-bucket`)
- **Global IP**: `{env}-{service}-ext-lb-ip` (e.g., `dev-static-apps-ext-lb-ip`)
- **URL map**: `{env}-{service}-ext-lb` (e.g., `dev-static-apps-ext-lb`)
- **Certificate**: `{env}-{service}-cert` (e.g., `dev-static-apps-cert`)
- **HTTPS proxy**: `{env}-{service}-https-proxy` (e.g., `dev-static-apps-https-proxy`)
- **Forwarding rule**: `{env}-{service}-forwarding-rule` (e.g., `dev-static-apps-forwarding-rule`)

Where:
- `{env}` = Environment (dev, staging, prod-us, prod-eu)
- `{service}` = Service name (static-apps, etc.)
- `{app-name}` = Individual app name (arrival-display, guest-ui, etc.)

## Best Practices

1. **Naming conventions**: Use consistent `{env}-` prefixes for all resource names
2. **Environment separation**: One load balancer per environment (dev/staging/prod)
3. **Version your assets**: Use content hashing in filenames for cache busting
4. **Monitor certificates**: Set up alerts for certificate expiration (though auto-renew should work)
5. **Test before production**: Validate in dev/staging environments first
6. **Lifecycle protection**: Keep `prevent_destroy = true` on production resources
7. **Document buckets**: Maintain mapping of hostnames to applications

## Migration Guide

### From Individual Load Balancers

If you have separate load balancers for each static app and want to consolidate:

1. **Create shared load balancer** with all hostnames
2. **Update DNS** gradually (one app at a time)
3. **Verify traffic** flows correctly
4. **Decommission old** load balancers after 24-48 hours

### From Path-Based to Hostname-Based

If you have path-based routing on shared domain and want dedicated domains:

1. **Set up new hostnames** in this module
2. **Update application** configurations to use new domains
3. **Keep old paths** active during transition
4. **Redirect old paths** to new domains after cutover

## Contributing

When modifying this module:
- Maintain hostname-based routing simplicity
- Test with multiple hostnames and bucket configurations
- Verify certificate provisioning in non-production first
- Document any breaking changes
- Update examples if variable structure changes

## Support

For issues or questions:
1. Check troubleshooting section above
2. Review GCP logs in Cloud Console
3. Verify Cloudflare DNS records
4. Check Certificate Manager status
5. Consult your infrastructure team

## License

[Your License Here]

