# ---------------------------------------------------------------------------
# 3. Terraform service account  (≈ an IAM role that Terraform assumes)
# ---------------------------------------------------------------------------
resource "google_service_account" "tf_deploy_sa" {
  project      = google_project.this.project_id
  account_id   = "tf-deploy-sa"
  display_name = "tf-deploy-sa"

  depends_on = [google_project_service.apis]
}

# Attach roles to the SA on the project.
# google_project_iam_member is ADDITIVE (safe). Avoid google_project_iam_policy /
# google_project_iam_binding until you understand they are AUTHORITATIVE and can
# wipe out other people's access.
resource "google_project_iam_member" "terraform" {
  for_each = toset(var.terraform_sa_roles)

  project = google_project.this.project_id
  role    = each.value
  member  = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}

# "Trust policy": allow YOUR user to impersonate the SA
# (≈ sts:AssumeRole). No JSON key files needed – never download SA keys.
resource "google_service_account_iam_member" "admin_can_impersonate" {
  service_account_id = google_service_account.tf_deploy_sa.name
  role               = "roles/iam.serviceAccountTokenCreator"
  member             = "user:${var.admin_email}"
}
# Billing role is granted on the BILLING ACCOUNT, not the project
# (budgets/alerts live on the billing account).
resource "google_billing_account_iam_member" "tf_deploy_sa_costs" {
  billing_account_id = var.billing_account_id
  role               = "roles/billing.costsManager"
  member             = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}
