# gke-autopilot

Regional GKE Autopilot cluster with private nodes, IP-restricted public control plane and a dedicated node service account.

## Diagram

```
  You (kubectl, Helm, Terraform)
          |
          | allowed only from authorized_networks
          v
+-----------------------------+
| Google-managed              |
|   Control plane             |
|   (public endpoint)         |
+-----------------------------+
          |
          v
+--------------------------------------------+
| VPC subnet (from vpc module)               |
|                                            |
|  +--------------------------------------+  |  runs as   +---------------------------------------+
|  | Autopilot nodes (private IPs only)   |-------------->| SA: <name>-nodes                      |
|  |   Pods      (pods range)             |  |            |   container.defaultNodeServiceAccount |
|  +--------------------------------------+  |            |   artifactregistry.reader             |
|    Services  (services range)              |            +---------------------------------------+
+--------------------------------------------+
          |
          | egress via NAT (vpc module, enable_nat)
          v
       Internet
```

## Usage

```hcl
module "gke" {
  source = "../modules/gke-autopilot"

  project_id          = "my-project"
  name                = "lab"
  region              = "europe-west8"
  network             = module.vpc.network_id
  subnetwork          = module.vpc.subnetwork_id
  pods_range_name     = module.vpc.pods_range_name
  services_range_name = module.vpc.services_range_name
  authorized_networks = [{ cidr_block = "1.2.3.4/32", display_name = "home" }]
}
```

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `project_id` | string | — | Project to create the cluster in |
| `name` | string | — | Cluster name, prefix for node SA |
| `region` | string | — | Cluster region (Autopilot is always regional) |
| `network` | string | — | VPC network ID |
| `subnetwork` | string | — | Subnet ID |
| `pods_range_name` | string | — | Secondary range name for pods |
| `services_range_name` | string | — | Secondary range name for services |
| `authorized_networks` | list(object) | — | CIDRs allowed to reach the control plane (IPv4 only) |
| `release_channel` | string | `REGULAR` | `RAPID`, `REGULAR` or `STABLE` |
| `deletion_protection` | bool | `true` | Block `terraform destroy` of the cluster |

## Outputs

| Name | Description |
|---|---|
| `name` | Cluster name |
| `location` | Cluster region |
| `endpoint` | Control plane endpoint (sensitive) |
| `ca_certificate` | Cluster CA certificate (sensitive) |
| `node_service_account` | Node SA email |

## Notes

- Nodes have no public IPs. Internet egress needs NAT (`vpc` module `enable_nat`).
- Maintenance window: weekends 00:00–08:00 UTC.
- Workload Identity is enabled by default in Autopilot.
- Spot pods per workload: `nodeSelector: cloud.google.com/gke-spot: "true"`.
- Billing is per pod resource requests. Free tier covers the management fee of one cluster per billing account.
- Access: `gcloud container clusters get-credentials <name> --region <region>`.
