moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}

moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["badge-presence-collector-internal.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-badge-presence-collector-web-pre-cutover-int-cert"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["badge-presence-collector-internal.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-badge-presence-collector-web-int-cert"]
}

# Move services DNS records from Internal to External LB
moved {
  from = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-badge-presence-collector-web-services"]
  to   = module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-us-badge-presence-collector-web-services"]
}

moved {
  from = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-badge-presence-collector-web-services-pre-cutover"]
  to   = module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-us-badge-presence-collector-web-services-pre-cutover"]
}

# Move internal DNS records from External to Internal LB
moved {
  from = module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-us-badge-presence-collector-web-int-cert"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-badge-presence-collector-web-int-cert"]
}

moved {
  from = module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-us-badge-presence-collector-web-pre-cutover-int-cert"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-badge-presence-collector-web-pre-cutover-int-cert"]
}
