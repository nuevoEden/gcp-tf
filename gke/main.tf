# Who Terraform runs as. Should print tf-deploy-sa, not your user.
data "google_client_openid_userinfo" "me" {}

output "running_as" {
  value = data.google_client_openid_userinfo.me.email
}
