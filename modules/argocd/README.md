# argocd

Argo CD on GKE Autopilot via the official Helm chart. Lean defaults: Spot pods, small explicit requests, no Dex, no notifications, UI over port-forward.

## Diagram

```
  You
   |  kubectl port-forward svc/argocd-server 8080:80
   v
+------------------------------------------------------------+
| namespace: argocd                    (Spot, Autopilot)     |
|                                                            |
|  +-------------+      +------------------------+           |
|  | server      |----->| application-controller |---------+ |
|  | UI + API    |      | reconciles Apps        |         | |
|  +-------------+      +------------------------+         | |
|         |                        |                       | |
|         v                        v                       v |
|  +-------------+      +------------------------+   Kubernetes API
|  | redis       |      | repo-server            |   (same cluster)
|  | cache       |      | renders manifests      |           |
|  +-------------+      +------------------------+           |
|                                  |                         |
|  +-------------+                 |                         |
|  | appset ctrl |                 |                         |
|  +-------------+                 |                         |
+----------------------------------|-------------------------+
                                   |  egress via NAT
                                   v
                              Git repos
```

## Usage

```hcl
module "argocd" {
  source = "../../modules/argocd"
}
```

With extra values:

```hcl
module "argocd" {
  source = "../../modules/argocd"
  values = [yamlencode({ server = { replicas = 2 } })]
}
```

The caller must configure the `helm` provider against the target cluster.

## Inputs

| Name | Type | Default | Description |
|---|---|---|---|
| `namespace` | string | `argocd` | Namespace to install into (created) |
| `chart_version` | string | `10.20.9` | argo-cd chart version (Argo CD v3.6.6) |
| `spot` | bool | `true` | Pin all pods to Spot capacity |
| `exec_enabled` | bool | `false` | Web terminal (pod exec) in the UI. Keep off outside labs; use audited `kubectl exec` |
| `values` | list(string) | `[]` | Extra YAML values, merged after defaults |

## Outputs

| Name | Description |
|---|---|
| `namespace` | Install namespace |
| `chart_version` | Installed chart version |
| `app_version` | Installed Argo CD version |
| `port_forward` | Command to reach the UI on http://localhost:8080 |
| `admin_password` | Command to print the initial admin password |

## Notes

- Autopilot bills per pod request. Pods without requests get Autopilot defaults (0.5 vCPU / 2 GiB), so every component sets small explicit requests.
- `server.insecure = true`: the server speaks plain HTTP; TLS is unnecessary behind port-forward. Put TLS on an Ingress/Gateway if exposed.
- Spot pods can be evicted at any time; Argo CD recovers on restart. Set `spot = false` for anything that matters.
- Login: user `admin`, password from the `admin_password` command. Delete `argocd-initial-admin-secret` after changing it.
