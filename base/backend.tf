# Bucket is created by this stack (state.tf). Runs as your user, no impersonation.
terraform {
  backend "gcs" {
    bucket = "gcp-practice-lab-b89f36-tfstate"
    prefix = "base"
  }
}
