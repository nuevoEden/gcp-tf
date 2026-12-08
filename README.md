# gcp-tf

GCP + GKE learning setup

## AWS → GCP

| AWS | GCP | Notes |
|---|---|---|
| Organization / OU | Organization / Folder | New billing signups auto-create an org (`gcloud organizations list`) |
| Account | Project | Unit of resources, billing and IAM. Project ID is global and permanent |
| IAM Role (assumed by apps/Terraform) | Service Account (SA) | Identity a workload or Terraform acts as |
| Trust policy + `sts:AssumeRole` | `roles/iam.serviceAccountTokenCreator` + impersonation | No key files needed |
| Policy attached to role | Role bound to member on a resource | Granted on project, bucket, SA, ... |
| `iam:PassRole` | `roles/iam.serviceAccountUser` | Needed to attach an SA to GKE nodes |
| Services always on | APIs enabled per project | Common error: `API not enabled` |
| S3 + DynamoDB backend | GCS backend | Native locking |
| Default VPC | Default network | Disabled here (`auto_create_network = false`) |
| IRSA / Pod Identity | Workload Identity | Pod → SA mapping in GKE |

## Layout

```
base/        project, APIs, Terraform SA, state bucket, budget (state in GCS, runs as your user)
```

## Setup

### 1. Tools

```bash
brew install hashicorp/tap/terraform
brew install --cask google-cloud-sdk
gcloud auth login --update-adc
```

### 2. Billing account

Create at https://console.cloud.google.com/billing (free trial, no charge until full account is activated). This also creates an org and "My First Project" (sandbox).

```bash
gcloud billing accounts list
gcloud organizations list
gcloud projects list
```

### 3. Sandbox as quota project

```bash
gcloud config set project <sandbox-id>
gcloud services enable cloudbilling.googleapis.com cloudresourcemanager.googleapis.com serviceusage.googleapis.com
gcloud auth application-default set-quota-project <sandbox-id>
```

### 4. Variables

`base/terraform.tfvars`:

```hcl
billing_account_id = "XXXXXX-XXXXXX-XXXXXX"
admin_email        = "you@gmail.com"
org_id             = "123456789012"
project_id_prefix  = "gcp-practice-lab"
project_name       = "gcp-practice-lab"
region             = "europe-west8"
quota_project      = "<sandbox-id>"
```

### 5. Project

```bash
cd base
echo 'terraform { backend "local" {} }' > backend_override.tf   # local state until the bucket exists
terraform init
terraform apply -target=google_project.this
```

### 6. Our project as quota project, delete sandbox

```bash
gcloud config set project <project-id>
gcloud services enable cloudbilling.googleapis.com cloudresourcemanager.googleapis.com serviceusage.googleapis.com
gcloud auth application-default set-quota-project <project-id>
gcloud projects delete <sandbox-id>
```

`terraform.tfvars`: `quota_project = "<project-id>"`

### 7. APIs

```bash
terraform apply -target=google_project_service.apis
```

### 8. Terraform service account

```bash
terraform apply \
  -target=google_service_account.tf_deploy_sa \
  -target=google_project_iam_member.terraform \
  -target=google_service_account_iam_member.admin_can_impersonate \
  -target=google_billing_account_iam_member.tf_deploy_sa_costs
```

### 9. State bucket

```bash
terraform apply -target=google_storage_bucket.tfstate -target=google_storage_bucket_iam_member.terraform_state
```

### 10. Budget

```bash
terraform apply -target=google_billing_budget.lab
```

Alerts only (€1, at 1% / 50% / 100% + forecast). Free trial is the real €0 guarantee.

### 11. State to bucket

`state.tf` backend block: set `bucket = "<project-id>-tfstate"`.

```bash
rm backend_override.tf
terraform init -migrate-state
terraform plan                      # no changes
rm terraform.tfstate terraform.tfstate.backup
```

## Troubleshooting

- Apply hangs on billing / `429 ... 764086051850`: no quota project (step 3). Ctrl-C, `terraform import google_project.this <project-id>`.
- Project missing in console: created without `org_id`. Set it and apply.
- `Cannot delete an inactive project`: already deleted.

## Notes

- Billing account is standalone, linked to the project. Console: ☰ → Billing.
- IAM is granted on the resource: project roles via `google_project_iam_member`, billing roles via `google_billing_account_iam_member`.
- `<number>-compute@developer.gserviceaccount.com` is the default VM SA, created with the Compute API.
- Other stacks use the same bucket with their own `prefix` and `impersonate_service_account`.

## Credentials

Stored in `~/.config/gcloud/` (≈ `~/.aws/`):

```
credentials.db                        # gcloud CLI logins
access_tokens.db                      # cached short-lived tokens
configurations/config_default         # account/project/region (≈ ~/.aws/config profile)
active_config                         # active configuration name
application_default_credentials.json  # ADC, used by Terraform
```

| | `gcloud auth login` | `gcloud auth application-default login` |
|---|---|---|
| Used by | `gcloud`, `gsutil`, `bq` only | Terraform, client libraries, other tools |
| Stored in | `credentials.db` (internal to gcloud) | `application_default_credentials.json` (well-known file) |
| AWS analogy | Creds only the CLI reads | `~/.aws/credentials` read by every SDK |

ADC lookup order (Terraform):
1. `GOOGLE_APPLICATION_CREDENTIALS` env var → JSON file
2. `~/.config/gcloud/application_default_credentials.json`
3. Metadata server on GCE / GKE / Cloud Run (≈ instance profile)

Switching the gcloud account does not change the Terraform account. Quota project errors with ADC: `gcloud auth application-default set-quota-project <project-id>`.

```bash
gcloud auth list                                     # CLI accounts
gcloud config list                                   # active config
gcloud auth application-default print-access-token   # verify ADC
```

Profiles: `gcloud config configurations create <name>`, switch with `gcloud config configurations activate <name>` or `CLOUDSDK_ACTIVE_CONFIG_NAME`.
