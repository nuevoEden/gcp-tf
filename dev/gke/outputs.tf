output "cluster_name" {
  value = module.gke.name
}

output "get_credentials" {
  value = "gcloud container clusters get-credentials ${module.gke.name} --region ${module.gke.location} --project ${data.google_client_config.this.project}"
}
