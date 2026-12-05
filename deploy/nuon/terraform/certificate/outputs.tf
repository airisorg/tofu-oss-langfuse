output "arn" {
  value       = aws_acm_certificate_validation.app.certificate_arn
  description = "The issued certificate, for the load balancer's HTTPS listener."
}

output "domain_name" {
  value       = local.domain_name
  description = "Langfuse's address without the scheme, such as langfuse.inl123.nuon.run."
}

output "app_url" {
  value       = "https://${local.domain_name}"
  description = "Langfuse's address. Its load balancer comes from the cluster's Ingress and external-dns makes its record, so this module, which owns the name, is the one Terraform output that can say it (installer.tofu.json)."
}
