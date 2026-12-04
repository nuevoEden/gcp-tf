# ---------------------------------------------------------------------------
# 4. Remote state bucket  (≈ S3 backend; GCS has native locking, no DynamoDB)
# ---------------------------------------------------------------------------
resource "google_storage_bucket" "tfstate" {
  project  = google_project.this.project_id
  name     = "${google_project.this.project_id}-tfstate" # bucket names are global too
  location = var.region

  uniform_bucket_level_access = true       # IAM only, no ACLs
  public_access_prevention    = "enforced" # ≈ S3 Block Public Access

  versioning {
    enabled = true
  }

  # Keep only the last 10 non-current state versions.
  lifecycle_rule {
    condition {
      num_newer_versions = 10
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  # Lab: allow destroy even if it contains state files.
  force_destroy = true

  depends_on = [google_project_service.apis]
}

# Terraform SA can read/write state – granted on the BUCKET only, not the project.
resource "google_storage_bucket_iam_member" "terraform_state" {
  bucket = google_storage_bucket.tfstate.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}
