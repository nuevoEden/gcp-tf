output "running_as" {
  value = data.google_client_openid_userinfo.me.email
}

output "project" {
  value = data.google_client_config.this.project
}

output "region" {
  value = data.google_client_config.this.region
}

output "cluster_name" {
  value = data.google_container_cluster.this.name
}

output "cluster_endpoint" {
  value = "https://${data.google_container_cluster.this.endpoint}"
}

output "cluster_ca_certificate" {
  value     = data.google_container_cluster.this.master_auth[0].cluster_ca_certificate
  sensitive = true
}

output "argocd_namespace" {
  value = module.argocd.namespace
}

output "argocd_version" {
  value = module.argocd.app_version
}

output "argocd_port_forward" {
  value = module.argocd.port_forward
}

output "argocd_admin_password" {
  value = module.argocd.admin_password
}

output "deploy_key_public" {
  value = tls_private_key.deploy_key.public_key_openssh
}
