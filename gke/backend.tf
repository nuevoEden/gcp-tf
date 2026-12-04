terraform {
  backend "gcs" {
    bucket                      = "gcp-practice-lab-b89f36-tfstate"
    prefix                      = "gke"
    impersonate_service_account = "tf-deploy-sa@gcp-practice-lab-b89f36.iam.gserviceaccount.com"
  }
}
