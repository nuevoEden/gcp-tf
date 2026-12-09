data "google_client_openid_userinfo" "me" {}

output "running_as" {
  value = data.google_client_openid_userinfo.me.email
}

data "google_client_config" "this" {}

data "http" "my_ip" {
  url = "https://ipv4.icanhazip.com"
}

locals {
  authorized_networks = concat(
    [{ cidr_block = "${chomp(data.http.my_ip.response_body)}/32", display_name = "current-ip" }],
    var.authorized_networks,
  )
}

module "vpc" {
  source = "../../modules/vpc"

  project_id = data.google_client_config.this.project
  name       = "lab"
  region     = data.google_client_config.this.region
  enable_nat = true
}

module "gke" {
  source = "../../modules/gke-autopilot"

  project_id          = data.google_client_config.this.project
  name                = "lab"
  region              = data.google_client_config.this.region
  network             = module.vpc.network_id
  subnetwork          = module.vpc.subnetwork_id
  pods_range_name     = module.vpc.pods_range_name
  services_range_name = module.vpc.services_range_name
  authorized_networks = local.authorized_networks
  deletion_protection = false
}
