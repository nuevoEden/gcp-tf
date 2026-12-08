variable "authorized_networks" {
  description = "CIDRs allowed to reach the GKE control plane, e.g. your public IP /32."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
}
