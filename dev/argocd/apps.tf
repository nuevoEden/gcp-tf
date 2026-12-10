resource "kubernetes_manifest" "apps" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "ApplicationSet"
    metadata = {
      name      = "apps"
      namespace = module.argocd.namespace
    }
    spec = {
      goTemplate        = true
      goTemplateOptions = ["missingkey=error"]
      generators = [{
        git = {
          repoURL     = local.repo_url
          revision    = "main"
          directories = [{ path = "k8s/apps/*" }]
        }
      }]
      template = {
        metadata = {
          name = "{{.path.basename}}"
        }
        spec = {
          project = "default"
          source = {
            repoURL        = local.repo_url
            targetRevision = "main"
            path           = "{{.path.path}}"
          }
          destination = {
            server    = "https://kubernetes.default.svc"
            namespace = "{{.path.basename}}"
          }
          syncPolicy = {
            automated = {
              prune    = true
              selfHeal = true
            }
            syncOptions = ["CreateNamespace=true"]
          }
        }
      }
    }
  }

  depends_on = [kubernetes_secret_v1.repo]
}

resource "kubernetes_manifest" "root" {
  manifest = {
    apiVersion = "argoproj.io/v1alpha1"
    kind       = "Application"
    metadata = {
      name      = "root"
      namespace = module.argocd.namespace
    }
    spec = {
      project = "default"
      source = {
        repoURL        = local.repo_url
        targetRevision = "main"
        path           = "k8s/argocd-apps"
      }
      destination = {
        server    = "https://kubernetes.default.svc"
        namespace = module.argocd.namespace
      }
      syncPolicy = {
        automated = {
          prune    = true
          selfHeal = true
        }
      }
    }
  }

  depends_on = [kubernetes_secret_v1.repo]
}
