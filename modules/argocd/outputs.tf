output "namespace" {
  value = helm_release.this.namespace
}

output "chart_version" {
  value = helm_release.this.version
}

output "app_version" {
  value = helm_release.this.metadata.app_version
}

output "port_forward" {
  value = "kubectl -n ${helm_release.this.namespace} port-forward svc/argocd-server 8080:80"
}

output "admin_password" {
  value = "kubectl -n ${helm_release.this.namespace} get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}
