# ---------------------------------------------------------------------------
# 1. The project  (≈ an AWS account)
# ---------------------------------------------------------------------------
# Project IDs are GLOBALLY unique and immutable, so add a random suffix.
resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_project" "this" {
  name            = var.project_name
  project_id      = "${var.project_id_prefix}-${random_id.suffix.hex}"
  billing_account = var.billing_account_id
  org_id          = var.org_id
  folder_id       = var.folder_id

  # Don't create the "default" VPC with wide-open firewall rules
  # (same idea as deleting the default VPC in AWS). We'll build our own.
  auto_create_network = false

  # Lab project: allow `terraform destroy` to actually delete it.
  # Use "PREVENT" for anything real.
  deletion_policy = "DELETE"

  labels = {
    purpose    = "gcp-practice-lab"
    managed-by = "terraform"
  }
}
