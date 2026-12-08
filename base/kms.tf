resource "google_kms_key_ring" "this" {
  project  = google_project.this.project_id
  name     = "base"
  location = var.region # must match the bucket location

  depends_on = [google_project_service.apis]
}

resource "google_kms_crypto_key" "tfstate" {
  name     = "tfstate"
  key_ring = google_kms_key_ring.this.id # No rotation_period: every new version costs ~$0.06/month.

  lifecycle {
    prevent_destroy = true
  }
}

data "google_storage_project_service_account" "gcs" {
  project = google_project.this.project_id
}

resource "google_kms_crypto_key_iam_member" "gcs_tfstate" {
  crypto_key_id = google_kms_crypto_key.tfstate.id
  role          = "roles/cloudkms.cryptoKeyEncrypterDecrypter"
  member        = "serviceAccount:${data.google_storage_project_service_account.gcs.email_address}"
}
