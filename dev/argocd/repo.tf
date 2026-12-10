locals {
  repo_url = "git@github.com:nuevoEden/gcp-tf.git"
}

resource "tls_private_key" "deploy_key" {
  algorithm = "ED25519"
}

resource "kubernetes_secret_v1" "repo" {
  metadata {
    name      = "repo-gcp-tf"
    namespace = module.argocd.namespace
    labels = {
      "argocd.argoproj.io/secret-type" = "repository"
    }
  }

  data = {
    type          = "git"
    url           = local.repo_url
    sshPrivateKey = tls_private_key.deploy_key.private_key_openssh
  }
}
