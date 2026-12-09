terraform {
  required_version = ">= 1.17"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 8.0"
    }
    http = {
      source  = "hashicorp/http"
      version = "~> 3.4"
    }
  }
}

provider "google" {
  project                     = "gcp-practice-lab-b89f36"
  region                      = "europe-west8"
  impersonate_service_account = "tf-deploy-sa@gcp-practice-lab-b89f36.iam.gserviceaccount.com"
}
