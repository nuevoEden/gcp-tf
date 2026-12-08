terraform {
  backend "gcs" {
    bucket = "gcp-practice-lab-b89f36-tfstate"
    prefix = "base"
  }
}

resource "google_storage_bucket" "tfstate" {
  project  = google_project.this.project_id
  name     = "${google_project.this.project_id}-tfstate"
  location = var.region

  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  encryption {
    default_kms_key_name = google_kms_crypto_key.tfstate.id
  }

  lifecycle_rule {
    condition {
      num_newer_versions = 10
      with_state         = "ARCHIVED"
    }
    action {
      type = "Delete"
    }
  }

  force_destroy = false

  depends_on = [
    google_project_service.apis,
    google_kms_crypto_key_iam_member.gcs_tfstate,
  ]
}

resource "google_storage_bucket_iam_member" "terraform_state" {
  bucket = google_storage_bucket.tfstate.name
  role   = "roles/storage.objectAdmin"
  member = "serviceAccount:${google_service_account.tf_deploy_sa.email}"
}
