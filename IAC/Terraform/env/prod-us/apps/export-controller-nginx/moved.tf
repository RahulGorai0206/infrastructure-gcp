
moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}

moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["export-controller-nginx.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-export-controller-nginx-pre-cutover-int-cert"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["export-controller-nginx.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-export-controller-nginx-int-cert"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["exports-api-production.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-export-controller-api-pre-cutover-int-cert"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["exports-api-production.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-export-controller-api-int-cert"]
}
