# dodge

Tiny browser game packaged as a local Helm chart. Argo CD finds `Chart.yaml` in `k8s/apps/dodge/` and renders it with Helm, so the same ApplicationSet that deploys plain manifests deploys this too.

```
 k8s/apps/dodge/                         namespace dodge
 ┌──────────────────────┐  helm template  ┌──────────────────────────────┐
 │ Chart.yaml           │ ──────────────► │ ConfigMap dodge-html         │
 │ values.yaml          │   (Argo CD      │   index.html (from files/)   │
 │ files/index.html     │    repo-server) │        │ mounted             │
 │ templates/           │                 │        ▼                     │
 │   configmap.yaml     │                 │ Deployment dodge (nginx,Spot)│
 │   deployment.yaml    │                 │        ▲                     │
 │   service.yaml       │                 │ Service dodge :80 ─► :8080   │
 └──────────────────────┘                 └──────────────────────────────┘
```

## Values

| Name | Default | Description |
|---|---|---|
| `replicaCount` | `1` | Pod replicas |
| `image.repository` | `nginxinc/nginx-unprivileged` | Web server image |
| `image.tag` | `1.27-alpine` | Image tag |
| `spot` | `true` | Schedule on Spot capacity |
| `resources` | 50m / 64Mi | Requests and limits |
| `service.port` | `80` | Service port |
| `game.title` | `Dodge` | Page and game title |
| `game.color` | `#4fd1c5` | Player colour |

## Notes

- `files/index.html` is rendered with `tpl`, so it can use values (`{{ .Values.game.title }}`).
- `checksum/html` annotation on the pod template rolls the Deployment whenever the HTML changes.
- Argo CD uses the Application name as the Helm release name (`dodge`).

## Local check

```bash
helm lint .
helm template dodge . | kubectl apply --dry-run=server -f -
```
