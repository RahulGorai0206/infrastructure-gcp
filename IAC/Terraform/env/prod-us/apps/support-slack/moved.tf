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
  to   = module.internal_lb.google_certificate_manager_certificate.int_cert
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["support-slack.services.prod-us.rahuldev.co"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-support-slack-cert-pre-dns-cutover"]
}


moved {
  from = google_certificate_manager_dns_authorization.int_cert_dns_auth["support-slack.services.rahul.com"]
  to   = module.internal_lb.google_certificate_manager_dns_authorization.int_cert_dns_auth["prod-us-support-slack-cert"]
}

moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["support-slack.services.prod-us.rahuldev.co"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-us-support-slack-cert-pre-dns-cutover"]
}


moved {
  from = cloudflare_dns_record.internal_lb_dns["support-slack.services.prod-us.rahuldev.co"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-support-slack-cert-pre-dns-cutover"]
}


moved {
  from = cloudflare_dns_record.internal_lb_certificate_validation["support-slack.services.rahul.com"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_certificate_validation["prod-us-support-slack-cert"]
}


moved {
  from = cloudflare_dns_record.internal_lb_dns["support-slack.services.rahul.com"]
  to   = module.internal_lb.cloudflare_dns_record.internal_lb_dns["prod-us-support-slack-cert"]
}
