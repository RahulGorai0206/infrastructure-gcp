# Cloudflare URL Rewrites - Dev Environment

This directory contains **all** Cloudflare URL rewrite rules for the dev environment in a single centralized location.

## Why Centralized?

Cloudflare rulesets work best when managed from a single Terraform state to avoid conflicts and make it easy to see all rules at once.

## Rules Managed Here

### Simple Apps (Strip All Queries)
- `arrivals.rahuldev.co` - Arrival Displays
- `boards.rahuldev.co` - Status Boards
- `guest.rahuldev.co` - Guest UI

### Dashboard (Selective Path Stripping)
- `dashboard.rahuldev.co` - Only strips queries for GCS bucket paths. See ./cloudflare.tf for details.

## Usage

```bash
cd IAC/Terraform/env/dev/common/cloudflare-url-rewrites
terraform init
terraform plan
terraform apply
```

## Adding New Rules

To add query stripping for a new app:

1. Add a new `rules` block in `cloudflare.tf`
2. Set the `expression` to match your domain/path
3. Apply changes: `terraform apply`

Example:
```hcl
# New App - example.rahuldev.co
rules {
  action      = "rewrite"
  description = "Strip all query params for example.rahuldev.co"
  enabled     = true
  expression  = "(http.host eq \"example.rahuldev.co\")"

  action_parameters {
    uri {
      query {
        value = ""
      }
    }
  }
}
```

## Temporarily Disabling Rules

To disable a specific rule without deleting it:

```hcl
rules {
  enabled = false  # Change true to false
  # ... rest of rule
}
```

Then run `terraform apply`.

## Testing

After applying, test your rules:

```bash
# Should return 200 OK (not "Unsupported query parameter")
curl -I "https://arrivals.rahuldev.co/?cors=value"
curl -I "https://dashboard.rahuldev.co/123/insights?location=1234"
```

## Viewing Rules in Cloudflare

Dashboard → Rules → Transform Rules → "Dev environment query string stripping"

