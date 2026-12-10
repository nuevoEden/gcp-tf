terraform {
  backend "gcs" {
    bucket                      = "gcp-practice-lab-b89f36-tfstate"
    prefix                      = "dev/argocd"
    impersonate_service_account = "tf-deploy-sa@gcp-practice-lab-b89f36.iam.gserviceaccount.com"
  }
}
