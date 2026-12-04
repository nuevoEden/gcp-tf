# ---------------------------------------------------------------------------
# 2. Enable APIs  (no AWS equivalent – in GCP services are OFF by default)
# ---------------------------------------------------------------------------
resource "google_project_service" "apis" {
  for_each = toset(var.apis)

  project = google_project.this.project_id
  service = each.value

  # Don't disable the API on destroy (avoids breaking things / slow destroys).
  disable_on_destroy = false
}
