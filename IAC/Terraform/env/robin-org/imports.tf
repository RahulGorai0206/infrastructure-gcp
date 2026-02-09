# =============================================================================
# RBN-DEVELOPMENT GITHUB OAUTH SERVICE ACCOUNT IMPORTS
# =============================================================================

# Import the service account
import {
  to = google_service_account.rbn_development_github_oauth_sa
  id = "projects/rbn-development/serviceAccounts/dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
}

# Import the workload identity pool
import {
  to = google_iam_workload_identity_pool.rbn_development_github_pool
  id = "projects/828407182283/locations/global/workloadIdentityPools/github"
}

# Import the workload identity pool provider
import {
  to = google_iam_workload_identity_pool_provider.rbn_development_github_provider
  id = "projects/828407182283/locations/global/workloadIdentityPools/github/providers/dev-github-provider"
}

# Import the IAM bindings for the service account
import {
  to = google_project_iam_member.rbn_development_github_oauth_roles["roles/artifactregistry.writer"]
  id = "rbn-development roles/artifactregistry.writer serviceAccount:dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.rbn_development_github_oauth_roles["roles/dataflow.developer"]
  id = "rbn-development roles/dataflow.developer serviceAccount:dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.rbn_development_github_oauth_roles["roles/iam.serviceAccountUser"]
  id = "rbn-development roles/iam.serviceAccountUser serviceAccount:dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
}

import {
  to = google_project_iam_member.rbn_development_github_oauth_roles["roles/storage.objectAdmin"]
  id = "rbn-development roles/storage.objectAdmin serviceAccount:dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com"
}

# Import the WIF binding for the service account
import {
  to = google_service_account_iam_member.rbn_development_github_oauth_wif_user
  id = "projects/rbn-development/serviceAccounts/dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com roles/iam.workloadIdentityUser principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/github/attribute.repository_owner/rahul"
}

# Import the Jenkins role WIF binding for the service account
import {
  to = google_service_account_iam_member.rbn_development_github_oauth_jenkins_role_wif_user
  id = "projects/rbn-development/serviceAccounts/dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com roles/iam.workloadIdentityUser principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool/attribute.aws_role/arn:aws:iam::290444451957:role/jenkins-role"
}

# Import the Jenkins assumed role WIF binding for the service account
import {
  to = google_service_account_iam_member.rbn_development_github_oauth_jenkins_assumed_role_wif_user
  id = "projects/rbn-development/serviceAccounts/dev-github-oauth-sa@rbn-development.iam.gserviceaccount.com roles/iam.workloadIdentityUser principalSet://iam.googleapis.com/projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool/attribute.aws_role/arn:aws:sts::290444451957:assumed-role/rahul-build-JenkinsEC2RoleFBC6D06B-15N9AFITTR2Y5"
}

# =============================================================================
# JENKINS WORKLOAD IDENTITY FEDERATION IMPORTS
# =============================================================================

# Import the Jenkins workload identity pool
import {
  to = google_iam_workload_identity_pool.jenkins_dev_pool
  id = "projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool"
}

# Import the Jenkins AWS provider
import {
  to = google_iam_workload_identity_pool_provider.jenkins_aws_provider
  id = "projects/828407182283/locations/global/workloadIdentityPools/jenkins-dev-pool/providers/jenkins-aws-provider-01"
}

