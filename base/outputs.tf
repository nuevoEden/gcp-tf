output "project_id" {
  value = google_project.this.project_id
}

output "terraform_service_account" {
  value = google_service_account.tf_deploy_sa.email
}

output "state_bucket" {
  value = google_storage_bucket.tfstate.name
}
