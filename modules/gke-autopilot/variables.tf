variable "project_id" {
  description = "Project to create the cluster in."
  type        = string
}

variable "name" {
  description = "Cluster name. Also used as prefix for the node service account."
  type        = string
}

variable "region" {
  description = "Region for the cluster. Autopilot clusters are always regional."
  type        = string
}

variable "network" {
  description = "VPC network ID or self link."
  type        = string
}

variable "subnetwork" {
  description = "Subnetwork ID or self link."
  type        = string
}

variable "pods_range_name" {
  description = "Secondary range name for pods."
  type        = string
}

variable "services_range_name" {
  description = "Secondary range name for services."
  type        = string
}

variable "authorized_networks" {
  description = "CIDRs allowed to reach the public control plane endpoint."
  type = list(object({
    cidr_block   = string
    display_name = string
  }))
}

variable "release_channel" {
  description = "GKE release channel: RAPID, REGULAR or STABLE."
  type        = string
  default     = "REGULAR"
}

variable "deletion_protection" {
  description = "Block terraform destroy of the cluster."
  type        = bool
  default     = true
}
