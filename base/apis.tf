resource "google_project_service" "apis" {
  for_each           = toset(var.apis)
  project            = google_project.this.project_id
  service            = each.value
  disable_on_destroy = false
}
