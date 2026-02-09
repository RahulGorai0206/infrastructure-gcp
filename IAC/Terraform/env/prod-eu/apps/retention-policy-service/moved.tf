moved {
  from = module.internal_lb
  to   = module.regional_internal_lb
}

# Certificate Resources
moved {
  from = google_certificate_manager_certificate.int_cert["retention-policy-service.prod-eu.rahuldev.co"]
  to   = module.regional_internal_lb.google_certificate_manager_certificate.int_cert["prod-eu-retention-policy-service-pre-cutover-int-cert"]
}
moved {
  from = google_certificate_manager_certificate.int_cert["retention-policy-service.rahul.eu"]
  to   = module.regional_internal_lb.google_certificate_manager_certificate.int_cert["prod-eu-retention-policy-service-int-cert"]
}

# DNS Authorizations
moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["retention-policy-service.prod-eu.rahuldev.co"]
  to   = module.regional_internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-eu-retention-policy-service-pre-cutover-int-cert"]
}
moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["retention-policy-service.rahul.eu"]
  to   = module.regional_internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-eu-retention-policy-service-int-cert"]
}

# Cloudflare Validation Records
moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["retention-policy-service.prod-eu.rahuldev.co"]
  to   = module.regional_internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-eu-retention-policy-service-pre-cutover-int-cert"]
}
moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["retention-policy-service.rahul.eu"]
  to   = module.regional_internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-eu-retention-policy-service-int-cert"]
}

# Cloudflare A Records (Only for the pre-cutover domain, as the other is disabled in tfvars)
moved {
  from = cloudflare_dns_record.internal_lb_dns["retention-policy-service.prod-eu.rahuldev.co"]
  to   = module.regional_internal_lb.cloudflare_dns_record.internal_lb_dns["prod-eu-retention-policy-service-pre-cutover-int-cert"]
}
