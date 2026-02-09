moved {
  from = module.artifact_registry["dev-us-east4-collabscore-gar"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["dev-us-east4-collabscore-gar"].module.artifact_registry.google_artifact_registry_repository.my_repo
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
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["mobile-map.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-mobile-map-service-cert-pre-dns-cutover"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["mobile-map.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-mobile-map-service-cert"]
}
