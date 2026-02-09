
moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}

moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-federation-insights-us-east4-int-cert"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-federation-insights-us-east4-int-cert"]
}

moved {
  from = cloudflare_dns_record.certificate_validation["prod-us-federation-insights-us-east4-int-cert"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-us-federation-insights-us-east4-int-cert"]
}

moved {
  from = module.internal_lb.google_compute_region_backend_service.default["prod-us-federation-insights-us-east4"]
  to   = module.internal_lb.google_compute_region_backend_service.default["prod-us-federation-insights-us-east4-int-lb"]
}
