variable "install_id" {
  type        = string
  description = "Nuon's id for this install. Every name this app makes starts with langfuse-<install_id>."

  validation {
    condition     = can(regex("^[a-z0-9]{1,26}$", var.install_id))
    error_message = "install_id must be 1 to 26 lowercase letters and digits, as Nuon makes them."
  }
}

variable "region" {
  type        = string
  description = "The customer's AWS Region, from Nuon's setup stack."
}

variable "cluster_name" {
  type        = string
  description = "The install's EKS cluster, from the sandbox."
}

variable "namespace" {
  type        = string
  default     = "langfuse"
  description = "The Kubernetes namespace Langfuse runs in, where the Secret goes."
}
