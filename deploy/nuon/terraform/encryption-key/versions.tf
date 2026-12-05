# Terraform and provider versions, and the providers Nuon runs this module with in the customer's account: AWS (to
# find the cluster and sign in to it), Kubernetes (to write the Secret) and random (to make the key).

terraform {
  required_version = ">= 1.11.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0, < 7.0.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = ">= 2.36.0, < 3.0.0"
    }
    random = {
      source  = "hashicorp/random"
      version = ">= 3.6.0, < 4.0.0" # random_bytes
    }
  }
}

provider "aws" {
  region = var.region

  default_tags {
    tags = {
      "install.nuon.co/id" = var.install_id
      "app"                = "langfuse"
    }
  }
}

data "aws_eks_cluster" "this" {
  name = var.cluster_name
}

# A short-lived token for the role Nuon runs this module as; its EKS access entry lets it write Secrets.
data "aws_eks_cluster_auth" "this" {
  name = var.cluster_name
}

provider "kubernetes" {
  host                   = data.aws_eks_cluster.this.endpoint
  cluster_ca_certificate = base64decode(data.aws_eks_cluster.this.certificate_authority[0].data)
  token                  = data.aws_eks_cluster_auth.this.token
}
