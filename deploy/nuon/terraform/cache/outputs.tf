output "address" {
  value       = aws_elasticache_replication_group.app.primary_endpoint_address
  description = "The cache's private address (REDIS_HOST)."
}

