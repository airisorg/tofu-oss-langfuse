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

variable "domain_name" {
  type        = string
  description = "Langfuse's address without the scheme, from the certificate component: the only origin the bucket answers browsers for."
}

variable "oidc_provider_arn" {
  type        = string
  description = "The EKS cluster's IAM OIDC provider, from the sandbox: Langfuse's pods take the bucket role through it (IRSA)."
}

variable "oidc_provider" {
  type        = string
  description = "That provider's issuer without the scheme, such as oidc.eks.us-east-1.amazonaws.com/id/ABC, from the sandbox."
}

variable "namespace" {
  type        = string
  default     = "langfuse"
  description = "The Kubernetes namespace Langfuse runs in."
}

variable "service_account" {
  type        = string
  default     = "langfuse"
  description = "The Kubernetes service account Langfuse's web and worker pods use."
}
