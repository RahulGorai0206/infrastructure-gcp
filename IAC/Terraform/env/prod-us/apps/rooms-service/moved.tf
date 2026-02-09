moved {
  from = module.artifact_registry["federation-custom-resource-internal-rest"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["federation-custom-resource-internal-rest"].module.artifact_registry.google_artifact_registry_repository.my_repo
}

moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}

moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["rooms-services.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-rooms-service-cert-pre-dns-cutover"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["rooms-services.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-rooms-service-cert"]
}

moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["rooms-services.prod-us.rahuldev.co"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-us-rooms-service-cert-pre-dns-cutover"]
}


moved {
  from = cloudflare_dns_record.internal_lb_dns["rooms-services.prod-us.rahuldev.co"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-rooms-service-cert-pre-dns-cutover"]
}


moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["rooms-services.rahul.com"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-us-rooms-service-cert"]
}


moved {
  from = cloudflare_dns_record.internal_lb_dns["rooms-services.rahul.com"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-rooms-service-cert"]
}
