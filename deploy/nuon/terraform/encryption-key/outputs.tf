output "secret_name" {
  value       = kubernetes_secret_v1.encryption_key.metadata[0].name
  description = "The Kubernetes Secret holding ENCRYPTION_KEY (key \"value\"). The key itself is never an output."
}
