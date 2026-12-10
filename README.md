# gcp-tf

GCP lab in Terraform: project bootstrap + GKE Autopilot + Argo CD.

## AWS → GCP

| AWS | GCP |
|---|---|
| Account | Project |
| IAM role | Service account |
| `sts:AssumeRole` | Impersonation (`roles/iam.serviceAccountTokenCreator`) |
| `iam:PassRole` | `roles/iam.serviceAccountUser` |
| Services always on | APIs enabled per project |
| S3 + DynamoDB backend | GCS backend (native locking) |
| SSE-KMS | CMEK (Cloud KMS) |
| IRSA | Workload Identity |

## Layout

```
base/        project, APIs, tf-deploy-sa, KMS, state bucket, budget   (runs as your user)
modules/     vpc, gke-autopilot, argocd
dev/gke/     VPC + GKE Autopilot                                    (runs as tf-deploy-sa)
dev/argocd/  Argo CD on the lab cluster (Helm)                      (runs as tf-deploy-sa)
```

State: `gs://<project-id>-tfstate`, prefixes `base`, `dev/gke`, `dev/argocd`.

## base

Prereqs: billing account, `gcloud auth login --update-adc`.

`base/terraform.tfvars`:

```hcl
admin_email        = "you@example.com"
billing_account_id = "XXXXXX-XXXXXX-XXXXXX"
org_id             = "<org-id>"
region             = "europe-west8"
quota_project      = "<existing-project-id>"
```

First run (local state until the bucket exists):

```bash
cd base
echo 'terraform { backend "local" {} }' > backend_override.tf
terraform init
terraform apply -target=google_project.this

gcloud auth application-default set-quota-project <project-id>
# tfvars: quota_project = "<project-id>"

terraform apply -target=google_project_service.apis
terraform apply
```

Move state to GCS (set `bucket` in `state.tf` first):

```bash
rm backend_override.tf
terraform init -migrate-state
```

## dev/gke

Your current public IPv4 is fetched at plan time and added to the control-plane allowlist. If it changes, run `terraform apply` again. Extra CIDRs are optional, in `dev/gke/terraform.tfvars`:

```hcl
authorized_networks = [{ cidr_block = "<cidr>", display_name = "office" }]
```

```bash
cd dev/gke
terraform init
terraform apply
gcloud container clusters get-credentials lab --region europe-west8
```

## dev/argocd

Separate root so the `helm` provider is configured from an existing cluster. Apply `dev/gke` first.

```bash
cd dev/argocd
terraform init
terraform apply
$(terraform output -raw argocd_port_forward)
```

UI: http://localhost:8080, user `admin`, password: `eval "$(terraform output -raw argocd_admin_password)"`.

## Teardown

```bash
gcloud projects delete <project-id>
```

Deletes everything, KMS keys included (30-day recovery window).
