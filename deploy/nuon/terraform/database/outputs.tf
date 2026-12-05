output "address" {
  value       = aws_db_instance.app.address
  description = "The database server's private address (DATABASE_HOST)."
}

output "port" {
  value       = tostring(aws_db_instance.app.port)
  description = "Its port (DATABASE_PORT)."
}

