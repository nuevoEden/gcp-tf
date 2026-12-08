resource "google_service_account" "tf_deploy_sa" {
  project      = google_project.this.project_id
  account_id   = "tf-deploy-sa"
  display_name = "tf-deploy-sa"

  depends_on = [google_project_service.apis]
}

resource "google_project_iam_member" "terraform" {
  for_each = toset(var.terraform_sa_roles)

  project = google_project.this.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}

resource "google_service_account_iam_member" "admin_can_impersonate" {
  service_account_id = google_service_account.tf_deploy_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}

resource "google_billing_account_iam_member" "tf_deploy_sa_costs" {
  billing_account_id = var.billing_account_id
  role               = "roles/billing.costsManager"
  member             = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}
