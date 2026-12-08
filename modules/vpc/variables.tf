variable "project_id" {
  description = "Project to create the VPC in."
  type        = string
}

variable "name" {
  description = "VPC name. Also used as prefix for subnet, router and NAT."
  type        = string
}

variable "region" {
  description = "Region for the subnet, router and NAT."
  type        = string
}

variable "nodes_cidr" {
  description = "Primary subnet range, used by nodes."
  type        = string
  default     = "10.10.0.0/20"
}

variable "pods_range_name" {
  description = "Name of the secondary range for pods."
  type        = string
  default     = "pods"
}

variable "pods_cidr" {
  description = "Secondary range for pods."
  type        = string
  default     = "10.20.0.0/16"
}

variable "services_range_name" {
  description = "Name of the secondary range for services."
  type        = string
  default     = "services"
}

variable "services_cidr" {
  description = "Secondary range for services."
  type        = string
  default     = "10.30.0.0/20"
}

variable "enable_nat" {
  description = "Create Cloud Router + NAT so private nodes and pods can reach the internet."
  type        = bool
  default     = false
}
