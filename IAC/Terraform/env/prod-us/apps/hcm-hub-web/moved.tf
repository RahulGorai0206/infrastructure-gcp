moved {
  from = module.artifact_registry["repo_01"].google_artifact_registry_repository.my_repo
  to   = module.app_docker_registry["repo_01"].module.artifact_registry.google_artifact_registry_repository.my_repo
}

moved {
  from = module.regional_internal_lb
  to   = module.internal_lb
}
moved {
  from = google_certificate_manager_certificate.int_cert
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert["prod-us-us-east4-hcm-hub-web-int-cert"]
}
moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-us-east4-hcm-hub-web-int-cert"]
}

moved {
  from = module.internal_lb.google_compute_region_backend_service.default["prod-us-us-east4-hcm-hub-web"]
  to   = module.internal_lb.google_compute_region_backend_service.default["prod-us-us-east4-hcm-hub-web-int-lb"]
}
