#!/bin/bash

# Remove Certificate Manager resources from state so they are not destroyed
terraform state rm 'module.shared_vpc_lb.google_certificate_manager_dns_authorization.dns_auth["prod-eu-teams-app-cert-pre-dns-cutover"]'
terraform state rm 'module.shared_vpc_lb.google_certificate_manager_certificate.managed_cert["prod-eu-teams-app-cert-pre-dns-cutover"]'
terraform state rm 'module.shared_vpc_lb.google_certificate_manager_dns_authorization.dns_auth["prod-eu-teams-app-cert"]'
terraform state rm 'module.shared_vpc_lb.google_certificate_manager_certificate.managed_cert["prod-eu-teams-app-cert"]'

# Remove Cloudflare DNS resources from state so they are not destroyed
terraform state rm 'module.shared_vpc_lb.cloudflare_dns_record.certificate_validation["prod-eu-teams-app-cert-pre-dns-cutover"]'
terraform state rm 'module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-eu-teams-app-cert-pre-dns-cutover"]'
terraform state rm 'module.shared_vpc_lb.cloudflare_dns_record.certificate_validation["prod-eu-teams-app-cert"]'
terraform state rm 'module.shared_vpc_lb.cloudflare_dns_record.load_balancer["prod-eu-teams-app-cert"]'