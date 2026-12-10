locals {
  small  = { requests = { cpu = "50m", memory = "128Mi" } }
  medium = { requests = { cpu = "100m", memory = "256Mi" } }
  large  = { requests = { cpu = "250m", memory = "512Mi" } }

  defaults = {
    global = {
      nodeSelector = var.spot ? { "cloud.google.com/gke-spot" = "true" } : {}
    }
    configs = {
      params = { "server.insecure" = true }
      cm     = { "exec.enabled" = var.exec_enabled }
    }
    dex           = { enabled = false }
    notifications = { enabled = false }

    controller      = { resources = local.large }
    repoServer      = { resources = local.medium }
    server          = { resources = local.small }
    applicationSet  = { resources = local.small }
    redis           = { resources = local.small }
    redisSecretInit = { resources = local.small }
  }
}

resource "helm_release" "this" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.chart_version
  namespace        = var.namespace
  create_namespace = true
  timeout          = 900

  values = concat([yamlencode(local.defaults)], var.values)
}
