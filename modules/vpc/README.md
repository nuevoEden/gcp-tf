# vpc

Custom-mode VPC with one regional subnet for GKE (VPC-native) and optional Cloud NAT.

## Diagram

```
+------------------------------------------------------------------+
| VPC: <name>  (custom mode, regional routing)                     |
|                                                                  |
|  +------------------------------------------------------------+  |
|  | Subnet: <name>-<region>                                    |  |
|  |   primary    nodes_cidr     10.10.0.0/20   (nodes)         |  |
|  |   secondary  pods_cidr      10.20.0.0/16   (pods)          |  |
|  |   secondary  services_cidr  10.30.0.0/20   (services)      |  |
|  +------------------------------------------------------------+  |
|        |                                  |                      |
|        | Private Google Access            | enable_nat = true    |
|        |                                  v                      |
|        |                    +----------------------------+       |
|        |                    | Cloud Router <name>-router |       |
|        |                    | Cloud NAT    <name>-nat    |       |
|        |                    +----------------------------+       |
+--------|----------------------------------|----------------------+
         v                                  v
  Google APIs                          Internet
  (Artifact Registry, GCS, ...)        (Docker Hub, GitHub, ...)
```

## Usage

```hcl
module "vpc" {
  source = "../modules/vpc"

  project_id = "my-project"
  name       = "lab"
  region     = "europe-west8"
  enable_nat = true
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | string | — | Project to create the VPC in |
| `name` | string | — | VPC name, prefix for subnet, router, NAT |
| `region` | string | — | Region for subnet, router, NAT |
| `nodes_cidr` | string | `10.10.0.0/20` | Primary subnet range (nodes) |
| `pods_range_name` | string | `pods` | Secondary range name for pods |
| `pods_cidr` | string | `10.20.0.0/16` | Secondary range for pods |
| `services_range_name` | string | `services` | Secondary range name for services |
| `services_cidr` | string | `10.30.0.0/20` | Secondary range for services |
| `enable_nat` | bool | `false` | Create Cloud Router + NAT for internet egress |

## Outputs

| Name | Description |
|---|---|
| `network_id` | VPC ID |
| `network_name` | VPC name |
| `subnetwork_id` | Subnet ID |
| `subnetwork_name` | Subnet name |
| `pods_range_name` | Secondary range name for pods |
| `services_range_name` | Secondary range name for services |

## Notes

- Private Google Access lets private nodes reach Google APIs without NAT.
- NAT is needed only for egress to the public internet (external registries, Git).
- NAT logs errors only.
