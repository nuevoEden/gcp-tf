module "argocd" {
  source = "../../modules/argocd"
  # Lab only: UI web terminal into pods. Keep disabled in real environments.
  exec_enabled = true
}
