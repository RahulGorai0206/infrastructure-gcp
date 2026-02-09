# Dashboard Load Balancer - Query String Stripping Reference

This document explains which paths on `dashboard.rahuldev.co` have query strings stripped and which paths preserve them.

## Summary

- **GCS Backend Buckets**: Query strings are **STRIPPED** (because GCS doesn't support them)
- **Cloud Run Backend Services**: Query strings are **PRESERVED** (because APIs need them)

## Paths with Query String Stripping (GCS Buckets)

These paths serve static files from Google Cloud Storage and will have query parameters removed before forwarding:

| Path Pattern                   | UI Name     | Bucket Name                     |
| ------------------------------ | ----------- | ------------------------------- |
| `/*/insights/**`               | Insights UI | `gcp-rahul-insights-ui-staging` |
| `/*/visits`                    | Visits UI   | `gcp-rahul-visits-ui-staging`   |
| `/*/visits/**`                 | Visits UI   | `gcp-rahul-visits-ui-staging`   |
| `/*/schedule/information`      | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/schedule/information/**`   | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/schedule/meeting-rooms`    | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/schedule/meeting-rooms/**` | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/schedule/week`             | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/schedule/week/**`          | Schedule UI | `gcp-rahul-schedule-ui-staging` |
| `/*/setup`                     | Setup UI    | `gcp-rahul-setup-ui-staging`    |
| `/*/setup/**`                  | Setup UI    | `gcp-rahul-setup-ui-staging`    |

### Examples (Query Params Stripped):

```
https://dashboard.rahuldev.co/123/insights?filter=active
→ Forwarded to GCS as: https://dashboard.rahuldev.co/123/insights

https://dashboard.rahuldev.co/456/visits?date=2024-01-01
→ Forwarded to GCS as: https://dashboard.rahuldev.co/456/visits

https://dashboard.rahuldev.co/789/schedule/week?view=calendar
→ Forwarded to GCS as: https://dashboard.rahuldev.co/789/schedule/week

https://dashboard.rahuldev.co/101/setup?step=2
→ Forwarded to GCS as: https://dashboard.rahuldev.co/101/setup
```

**Note**: Query parameters remain visible in the browser URL and accessible via `window.location.search` in JavaScript. They are only stripped when Cloudflare forwards the request to GCS.

## Paths WITHOUT Query String Stripping (Cloud Run Services)

These paths serve dynamic content from Cloud Run and will preserve all query parameters:

| Path Pattern           | Service Name      | Description        |
| ---------------------- | ----------------- | ------------------ |
| `/api/**`              | Dashboard Service | API endpoints      |
| `/sso/**`              | Dashboard Service | SSO authentication |
| `/img/**`              | Dashboard Service | Image serving      |
| `/languages/*.json`    | Dashboard Service | Language files     |
| `/api/support/release` | Dashboard Service | Release info       |
| `/*/tickets`           | Tickets UI        | Ticketing system   |
| `/*/tickets/**`        | Tickets UI        | Ticketing system   |
| `/*/tickets/static/**` | Tickets UI        | Static assets      |
| `/*/people`            | People UI         | People management  |
| `/*/people/`           | People UI         | People management  |
| `/*/people/static/**`  | People UI         | Static assets      |
| `/*/deliveries`        | Deliveries UI     | Deliveries system  |
| `/*/deliveries/**`     | Deliveries UI     | Deliveries system  |
| `/*/user-upload/**`    | User Upload UI    | File uploads       |
| `/*/officeV2`          | Office UI         | Office management  |
| `/*/officeV2/**`       | Office UI         | Office management  |

### Examples (Query Params Preserved):

```
https://dashboard.rahuldev.co/api/users?limit=10&offset=20
→ Forwarded to Cloud Run with: ?limit=10&offset=20

https://dashboard.rahuldev.co/123/tickets?status=open&assignee=me
→ Forwarded to Cloud Run with: ?status=open&assignee=me

https://dashboard.rahuldev.co/456/deliveries?date=2024-01-01
→ Forwarded to Cloud Run with: ?date=2024-01-01
```

## Why This Matters

### For GCS Buckets:

- **Problem**: GCS returns `400 Bad Request` with "Unsupported query parameter" error when query strings are present
- **Solution**: Strip query params at Cloudflare edge before forwarding to GCS
- **SPA Support**: Client-side JavaScript can still read query params for routing (e.g., `?tab=settings`)

### For Cloud Run Services:

- **Need**: APIs and backend services often require query parameters for filtering, pagination, etc.
- **Solution**: Preserve query params when forwarding to Cloud Run services
- **Examples**:
  - `?limit=10` for pagination
  - `?filter=active` for filtering
  - `?status=open` for queries

## Testing

### Test GCS Bucket Paths (Should Work):

```bash
# These should all return 200 OK (not "Unsupported query parameter")
curl -I "https://dashboard.rahuldev.co/123/insights?test=value"
curl -I "https://dashboard.rahuldev.co/456/visits?filter=active"
curl -I "https://dashboard.rahuldev.co/789/schedule/information?date=today"
curl -I "https://dashboard.rahuldev.co/101/setup?step=1"
```

### Test Cloud Run Service Paths (Should Also Work):

```bash
# These should all return appropriate responses with query params intact
curl -I "https://dashboard.rahuldev.co/api/users?limit=10"
curl -I "https://dashboard.rahuldev.co/123/tickets?status=open"
curl -I "https://dashboard.rahuldev.co/456/deliveries?date=2024-01-01"
```

## Configuration

The Cloudflare URL rewrite rules are defined in:

```
IAC/Terraform/env/dev/common/dashboard-load-balancer/cloudflare.tf
```

The rule uses regex patterns to match only the GCS bucket paths, leaving all other paths untouched.

## Troubleshooting

### "Unsupported query parameter" Error on GCS Bucket Path

**Problem**: Query params not being stripped for a GCS bucket path

**Check**:

1. Verify the path matches one of the patterns in the Cloudflare ruleset
2. Check that the Cloudflare rule is enabled (`enabled = true`)
3. Confirm the ruleset was created: `terraform state list | grep cloudflare_ruleset`
4. View in Cloudflare dashboard: Rules → Transform Rules

**Solution**:

- Update the regex pattern in `cloudflare.tf` to include the path
- Run `terraform apply` to update the ruleset

### API Not Receiving Query Parameters

**Problem**: A Cloud Run service path is missing query params

**Check**:

1. Ensure the path is NOT listed in the GCS bucket patterns
2. Verify it's routing to a backend service, not a backend bucket
3. Check the route rules in `terraform.tfvars`

**Solution**:

- If accidentally included in bucket patterns, remove it from `cloudflare.tf`
- Run `terraform apply` to update

## Maintenance

When adding new paths to the dashboard:

1. **New GCS Bucket Path**: Add a new rule to `cloudflare.tf`
2. **New Cloud Run Service Path**: No changes needed (query params preserved by default)
3. Always test both with and without query parameters after changes
