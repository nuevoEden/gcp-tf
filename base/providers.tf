terraform {
  required_version = ">= 1.17"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.9"
    }
  }
}

provider "google" {
  region = var.region

  # Bill API quota to this project, not Google's shared gcloud project.
  user_project_override = true
  billing_project       = var.quota_project
}
