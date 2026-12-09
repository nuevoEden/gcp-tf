variable "authorized_networks" {
  description = "Extra CIDRs allowed to reach the GKE control plane. Your current public IP is added automatically."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
  default = []
}
