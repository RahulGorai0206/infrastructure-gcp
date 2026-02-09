# External Static App Load Balancer Module - Private Bucket Access

This Terraform module creates a Google Cloud External HTTPS Load Balancer for hosting multiple static web applications from **private** Google Cloud Storage (GCS) buckets using HMAC authentication. This approach provides enhanced security by keeping buckets completely private while allowing authenticated CDN access.

## 🔐 Security Architecture

Unlike the standard backend bucket approach, this module uses:
- **Backend Services** with HMAC authentication (AWS v4 signature)
- **Service Accounts** with dedicated HMAC keys per bucket
- **Private GCS buckets** with no public access
- **Network Endpoint Groups** pointing to storage.googleapis.com

### How It Works

```
User Request
    ↓
Cloud Load Balancer (with SSL/TLS)
    ↓
Backend Service (adds HMAC signature)
    ↓
Network Endpoint Group (INTERNET_FQDN_PORT)
    ↓
{bucket-name}.storage.googleapis.com:443
    ↓
GCS validates HMAC signature
    ↓
Private GCS Bucket (only service account has access)
    ↓
CDN Cache + Response
```

**Key Security Benefits:**
- ✅ Buckets remain completely private (no `allUsers` access)
- ✅ Service account principle of least privilege
- ✅ Auditable access via service account logs
- ✅ HMAC keys can be rotated without bucket changes
- ✅ Compliance-friendly for sensitive static assets

## Architecture Comparison

### Standard Approach (Backend Bucket)
```hcl
resource "google_compute_backend_bucket" "example" {
  bucket_name = "my-bucket"  # Bucket needs public or special access
}
```
- Direct GCS integration
- Requires public or backend bucket IAM access
- Simpler but less secure

### This Module (Backend Service + HMAC)
```hcl
resource "google_compute_backend_service" "example" {
  security_settings {
    aws_v4_authentication {
      access_key_id = google_storage_hmac_key.key.access_id
      access_key    = google_storage_hmac_key.key.secret
    }
  }
}
```
- HTTPS API with HMAC authentication
- True private bucket access
- Enhanced security posture

## Features

- **🔒 Private Bucket Access**: Buckets stay completely private
- **🔑 HMAC Authentication**: AWS v4 signature for GCS access
- **👤 Service Account Per Bucket**: Isolated credentials
- **🌐 Hostname-Based Routing**: Each hostname → dedicated bucket
- **🔐 Automatic HTTPS**: Google-managed SSL certificates
- **⚡ CDN Enabled**: Cloud CDN with configurable cache policies
- **🔄 HTTP → HTTPS Redirect**: Automatic upgrade
- **🛡️ Security Headers**: Default security headers with override capability
- **☁️ Cloudflare Integration**: Automatic DNS and certificate validation

## Prerequisites

1. **GCS Buckets**: Created and configured with content
2. **Cloudflare Account**: Domain managed in Cloudflare
3. **Cloudflare API Token**: Stored in Google Secret Manager
4. **GCP APIs Enabled**:
   - Compute Engine API
   - Certificate Manager API
   - IAM API
   - Storage API

## Usage

### Basic Example

```hcl
module "static_apps_lb_private" {
  source = "../../../../modules/ext-static-app-lb-private"

  host_project_id    = "my-host-project"
  service_project_id = "my-service-project"

  hostname_bucket_map = {
    "app.example.com" = {
      gcs_bucket_name      = "my-private-app-bucket"
      backend_service_name = "app-backend-service"
      neg_name             = "app-neg"
      service_account_id   = "cdn-app"
      description          = "App static assets (private)"
    }
    "docs.example.com" = {
      gcs_bucket_name      = "my-private-docs-bucket"
      backend_service_name = "docs-backend-service"
      neg_name             = "docs-neg"
      service_account_id   = "cdn-docs"
      description          = "Documentation (private)"
    }
  }

  domains = [
    "app.example.com",
    "docs.example.com"
  ]

  address_name            = "static-apps-private-ip"
  certificate_name        = "static-apps-private-cert"
  url_map_name            = "static-apps-private-lb"
  target_https_proxy_name = "static-apps-private-https-proxy"
  forwarding_rule_name    = "static-apps-private-forwarding-rule"

  cloudflare_zone_id               = "your-zone-id"
  cloudflare_api_token_secret_name = "cloudflare-api-token"
}
```

### Advanced Example with Custom CDN Policy

```hcl
module "static_apps_lb_private" {
  source = "../../../../modules/ext-static-app-lb-private"

  host_project_id    = "my-host-project"
  service_project_id = "my-service-project"

  hostname_bucket_map = {
    "app.example.com" = {
      gcs_bucket_name         = "my-private-bucket"
      backend_service_name    = "app-backend-service"
      neg_name                = "app-neg"
      service_account_id      = "cdn-app"
      compression_mode        = "AUTOMATIC"

      # Custom security headers
      custom_response_headers = [
        "X-Frame-Options: SAMEORIGIN",
        "Content-Security-Policy: default-src 'self'",
        "Strict-Transport-Security: max-age=31536000"
      ]

      # Custom CDN policy for HTTPS endpoints
      cdn_policy = {
        cache_mode                   = "FORCE_CACHE_ALL"
        client_ttl                   = 7200
        default_ttl                  = 7200
        max_ttl                      = 172800
        negative_caching             = true
        serve_while_stale            = 86400
        signed_url_cache_max_age_sec = 0
      }
    }
  }

  domains = ["app.example.com"]

  # ... other required variables
}
```

## GCS Bucket Requirements

### Bucket Configuration

Your GCS buckets should be configured for **private access**:

```hcl
resource "google_storage_bucket" "private_bucket" {
  name     = "my-private-bucket"
  location = "US"

  # Required for private bucket approach
  uniform_bucket_level_access = true

  # Optional but recommended for complete privacy
  public_access_prevention = "enforced"

  # Optional: Website configuration
  website {
    main_page_suffix = "index.html"
    not_found_page   = "404.html"
  }
}
```

**Note**: This module automatically grants `roles/storage.legacyObjectReader` to the created service accounts. No manual IAM configuration needed!

### DO NOT Grant Public Access

❌ **Don't do this:**
```bash
gsutil iam ch allUsers:objectViewer gs://my-bucket  # Not needed!
```

✅ **The module handles permissions automatically** via service account HMAC keys.

## CDN Configuration

### Default CDN Policy

Optimized for HTTPS backend endpoints:

```hcl
cdn_policy = {
  cache_mode                   = "FORCE_CACHE_ALL"    # Force caching for HTTPS
  client_ttl                   = 3600                 # 1 hour
  default_ttl                  = 3600                 # 1 hour
  max_ttl                      = 86400                # 24 hours
  negative_caching             = true                 # Cache 404s
  serve_while_stale            = 86400                # Serve stale if origin down
  signed_url_cache_max_age_sec = 0                    # No signed URL caching
}
```

### Why `FORCE_CACHE_ALL`?

For HTTPS backend endpoints (like storage.googleapis.com), `FORCE_CACHE_ALL` is recommended:
- Ignores `Cache-Control` headers from origin
- Ensures consistent caching behavior
- Reduces origin requests

### Cache Invalidation

```bash
# Invalidate specific paths
gcloud compute url-maps invalidate-cdn-cache URL_MAP_NAME \
    --path "/index.html" \
    --project PROJECT_ID

# Invalidate everything
gcloud compute url-maps invalidate-cdn-cache URL_MAP_NAME \
    --path "/*" \
    --project PROJECT_ID
```

## Security Configuration

### HMAC Authentication

The module automatically:
1. Creates a service account per bucket
2. Generates HMAC keys (access ID + secret)
3. Grants `roles/storage.legacyObjectReader` to service account
4. Configures backend service with HMAC credentials

**HMAC secrets are stored in Terraform state** - ensure your state backend is secure!

### Custom Request Headers

The module automatically sets:
```
Host: {bucket-name}.storage.googleapis.com
Cookie:  (empty - prevents HMAC auth failures)
```

You can add additional custom headers:
```hcl
custom_request_headers = [
  "X-Custom-Header: value"
]
```

### Security Response Headers

Default headers applied to all responses:
```
X-Frame-Options: DENY
X-Content-Type-Options: nosniff
X-XSS-Protection: 1; mode=block
Referrer-Policy: strict-origin-when-cross-origin
X-Cache-Hit: {cdn_cache_status}  (automatically added)
```

Override per hostname:
```hcl
custom_response_headers = [
  "X-Frame-Options: SAMEORIGIN",
  "Content-Security-Policy: default-src 'self'"
]
```

## Variables

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| `host_project_id` | Host project ID (Shared VPC) | `string` | - | yes |
| `service_project_id` | Service project ID | `string` | - | yes |
| `domains` | List of domain names | `list(string)` | - | yes |
| `hostname_bucket_map` | Hostname to bucket mappings | `map(object)` | - | yes |
| `address_name` | Global IP address name | `string` | - | yes |
| `certificate_name` | Certificate name | `string` | - | yes |
| `url_map_name` | URL map name | `string` | - | yes |
| `target_https_proxy_name` | HTTPS proxy name | `string` | - | yes |
| `forwarding_rule_name` | Forwarding rule name | `string` | - | yes |
| `cloudflare_zone_id` | Cloudflare Zone ID | `string` | - | yes |
| `cloudflare_api_token_secret_name` | Secret Manager secret name | `string` | - | yes |
| `certificate_location` | Certificate location | `string` | `"global"` | no |
| `certificate_description` | Certificate description | `string` | See code | no |
| `default_custom_response_headers` | Default security headers | `list(string)` | See code | no |
| `enable_http_redirect` | Enable HTTP → HTTPS redirect | `bool` | `true` | no |
| `dummy_aws_region` | Dummy region for HMAC config | `string` | `"us-central1"` | no |

### hostname_bucket_map Object Structure

```hcl
{
  gcs_bucket_name         = string          # Required: GCS bucket name
  backend_service_name    = string          # Optional: Backend service name
  neg_name                = string          # Optional: Network endpoint group name
  service_account_id      = string          # Optional: Service account ID
  description             = string          # Optional: Description
  compression_mode        = string          # Optional: "AUTOMATIC" or "DISABLED"
  custom_request_headers  = list(string)    # Optional: Extra request headers
  custom_response_headers = list(string)    # Optional: Custom response headers
  cdn_policy = object({                     # Optional: CDN configuration
    cache_mode                   = string   # "FORCE_CACHE_ALL" recommended
    client_ttl                   = number
    default_ttl                  = number
    max_ttl                      = number
    negative_caching             = bool
    serve_while_stale            = number
    signed_url_cache_max_age_sec = number
  })
}
```

## Outputs

| Name | Description |
|------|-------------|
| `load_balancer_ip_address` | Static IP of the load balancer |
| `backend_service_ids` | Map of hostnames → backend service IDs |
| `service_account_emails` | Map of hostnames → service account emails |
| `hmac_access_ids` | Map of hostnames → HMAC access IDs (not secrets) |
| `certificate_id` | Managed certificate ID |
| `url_map_id` | URL map ID |
| `hostnames` | List of configured hostnames |
| `cloudflare_dns_records` | Cloudflare DNS records created |
| `network_endpoint_groups` | Network endpoint group details |

## Performance Considerations

### vs. Backend Bucket Approach

**Cache Hits (90%+ of traffic):**
- ✅ **Zero difference** - served from CDN edge

**Cache Misses:**
- ⚠️ **~5-20ms additional overhead** for:
  - HMAC signature computation
  - HTTPS handshake with storage.googleapis.com
  - Extra header processing

**Real-world impact:**
- Imperceptible for static web apps (SPAs, landing pages)
- CDN caching makes backend routing overhead negligible
- Security benefits far outweigh minimal performance cost

### Optimization Tips

1. **Longer TTLs**: Increase cache times to reduce origin requests
2. **Cache busting**: Use content hashing in filenames
3. **Monitor cache hit ratio**: Target 95%+ cache hits
4. **Pre-warm CDN**: Hit all URLs after deployment

## Troubleshooting

### Certificate Not Provisioning

**Symptoms**: Certificate stuck in "PROVISIONING"

**Solutions**:
- Wait up to 60 minutes for initial provisioning
- Verify DNS records in Cloudflare
- Check API token has `Zone:DNS:Edit` permissions
- Review Certificate Manager in GCP Console

### 403 Forbidden Errors

**Symptoms**: Access denied to bucket

**Solutions**:
- Verify service account has `roles/storage.legacyObjectReader`
- Check HMAC key is active
- Review bucket IAM: `gsutil iam get gs://bucket-name`
- Ensure bucket `uniform_bucket_level_access = true`

### HMAC Authentication Failures

**Symptoms**: 401 or signature mismatch errors

**Solutions**:
- Verify `Cookie:` header is set (empty)
- Check `Host:` header matches bucket FQDN
- Confirm HMAC keys are correctly configured
- Review backend service security settings

### CDN Not Caching

**Symptoms**: Low cache hit ratio

**Solutions**:
- Use `cache_mode = "FORCE_CACHE_ALL"` for HTTPS backends
- Verify TTL settings are appropriate
- Check `X-Cache-Hit` response header
- Ensure query strings are handled correctly

## Migration from Backend Bucket

If migrating from the standard `ext-static-app-lb` module:

1. **Test first**: Deploy to test environment with different hostnames
2. **Compare performance**: Measure TTFB, cache hits, response times
3. **Plan cutover**: See migration guide in test environment README
4. **Update buckets**: Remove public access after migration
5. **Monitor**: Watch metrics for 24-48 hours

## Security Best Practices

1. **Secure Terraform State**: HMAC secrets are in state - use encrypted remote backend
2. **Rotate HMAC Keys**: Periodically rotate keys for compliance
3. **Minimal IAM**: Service accounts have only `legacyObjectReader` role
4. **Enable Audit Logs**: Monitor service account access to buckets
5. **Private Buckets**: Use `public_access_prevention = "enforced"`

## Cost Considerations

**Additional Costs vs. Backend Bucket:**
- Backend services: Same cost as backend buckets
- Service accounts: Free
- HMAC keys: Free
- Network endpoint groups: Free
- **Total additional cost: $0**

**Standard costs apply:**
- Load Balancer: ~$18/month base
- Global IP: ~$7.30/month
- Cloud CDN: $0.02-$0.08/GB
- GCS storage & egress: Standard rates

## Limitations

1. **Terraform state security**: HMAC secrets stored in state
2. **HMAC key rotation**: Manual process, requires Terraform apply
3. **Service account limit**: 100 service accounts per project (unlikely to hit)
4. **Certificate limit**: Max 100 domains per certificate
5. **HTTPS only**: Backend must use HTTPS (storage.googleapis.com requires it)

## Contributing

When modifying this module:
- Test with real private buckets
- Verify HMAC authentication works
- Document any security implications
- Update examples if variables change

## Support

For issues or questions:
1. Check troubleshooting section above
2. Review GCP Console → Load Balancing
3. Check IAM & Admin → Service Accounts
4. Verify HMAC keys in Cloud Storage settings
5. Consult your infrastructure team

## References

- [GCP Backend Services with Private Origin Auth](https://cloud.google.com/load-balancing/docs/https/setting-up-https-serverless#configure-private-origin)
- [GCS HMAC Keys](https://cloud.google.com/storage/docs/authentication/hmackeys)
- [Original Gist](https://gist.github.com/markmssd/430155388f29fef4fe1d666c97c1ad5a)
- [Medium Article by Navya Dwarakanath](https://medium.com/@thetechbytes/private-gcs-bucket-access-through-google-cloud-cdn-430d940ebad9)

