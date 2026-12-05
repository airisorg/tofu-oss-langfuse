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

variable "vpc_id" {
  type        = string
  description = "The install's VPC, from Nuon's setup stack."
}

variable "auth_token_secret_arn" {
  type        = string
  description = "The secret Nuon's setup stack generated for the cache's AUTH token (secrets.toml redis_auth_token)."
}

variable "node_type" {
  type        = string
  default     = "cache.t4g.micro"
  description = "The cache node size."

  validation {
    condition     = can(regex("^cache\\.[a-z0-9]+\\.[a-z0-9]+$", var.node_type))
    error_message = "node_type must be an ElastiCache node type, such as cache.t4g.micro."
  }
}

variable "client_security_group_id" {
  type        = string
  description = "The security group whose members may connect: the EKS cluster's primary security group, which EKS Auto Mode's nodes and pods use."
}
