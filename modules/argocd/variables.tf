variable "namespace" {
  description = "Namespace to install Argo CD into."
  type        = string
  default     = "argocd"
}

variable "chart_version" {
  description = "argo-cd Helm chart version."
  type        = string
  default     = "10.20.9"
}

variable "spot" {
  description = "Run all Argo CD pods on Spot capacity."
  type        = bool
  default     = true
}

variable "exec_enabled" {
  description = "Enable the web terminal (pod exec) in the Argo CD UI."
  type        = bool
  default     = false
}

variable "values" {
  description = "Extra Helm values (YAML strings), merged after the module defaults."
  type        = list(string)
  default     = []
}
