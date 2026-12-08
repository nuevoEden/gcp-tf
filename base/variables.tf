variable "billing_account_id" {
  description = "Billing account ID, format XXXXXX-XXXXXX-XXXXXX (gcloud billing accounts list)."
  type        = string
}

variable "admin_email" {
  description = "Your Google account email. It will be allowed to impersonate the Terraform service account."
  type        = string
}

variable "project_id_prefix" {
  description = "Prefix for the globally-unique project ID. A random suffix is appended."
  type        = string
  default     = "gcp-practice-lab"
}

variable "project_name" {
  description = "Human-friendly project name (display only, can change later)."
  type        = string
  default     = "gcp-practice-lab"
}

variable "org_id" {
  description = "Organization ID to create the project under. Leave null for a personal (gmail) account with no org."
  type        = string
  default     = null
}

variable "folder_id" {
  description = "Folder ID to create the project under (mutually exclusive with org_id)."
  type        = string
  default     = null
}

variable "region" {
  description = "Default region (europe-west8 = Milan)."
  type        = string
  default     = "europe-west8"
}

variable "apis" {
  description = "APIs to enable in the project. In GCP every service must be switched on per project."
  type        = list(string)
  default = [
    "cloudresourcemanager.googleapis.com", # projects / IAM policies
    "serviceusage.googleapis.com",         # enabling other APIs
    "cloudbilling.googleapis.com",         # billing link (ADC quota project)
    "billingbudgets.googleapis.com",       # budget alerts
    "iam.googleapis.com",                  # service accounts
    "iamcredentials.googleapis.com",       # SA impersonation (like STS)
    "compute.googleapis.com",              # VPC, subnets, firewalls, VMs
    "container.googleapis.com",            # GKE
    "storage.googleapis.com",              # GCS (state bucket)
    "cloudkms.googleapis.com",             # KMS (CMEK for state bucket)
    "logging.googleapis.com",
    "monitoring.googleapis.com",
  ]
}

variable "terraform_sa_roles" {
  description = "Project-level roles for the Terraform service account (enough to build VPC + GKE)."
  type        = list(string)
  default = [
    "roles/container.admin",                 # GKE clusters & node pools
    "roles/compute.networkAdmin",            # VPC, subnets, routers, NAT
    "roles/compute.securityAdmin",           # firewall rules
    "roles/iam.serviceAccountAdmin",         # create SAs (e.g. GKE node SA)
    "roles/iam.serviceAccountUser",          # attach SAs to nodes (~ iam:PassRole)
    # Lab trade-off: projectIamAdmin lets this SA grant itself any role (incl. owner).
    # In production, restrict it with an IAM condition limiting which roles it can grant.
    "roles/resourcemanager.projectIamAdmin", # grant roles to those SAs
    "roles/serviceusage.serviceUsageAdmin",  # enable more APIs later
  ]
}

variable "budget_amount" {
  description = "Monthly budget in billing account currency. Alerts fire at % of this."
  type        = number
  default     = 1
}

variable "quota_project" {
  description = "Project that API quota is billed to (sandbox at first, then this project)."
  type        = string
}
