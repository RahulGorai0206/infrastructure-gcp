
moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}

moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["crc-internal.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-fed-cr-internal-rest-ue4-int-cert"]
}
