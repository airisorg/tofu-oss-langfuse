output "bucket_name" {
  value       = aws_s3_bucket.data.bucket
  description = "Langfuse's bucket, for its Helm values."
}

output "role_arn" {
  value       = aws_iam_role.data.arn
  description = "The role Langfuse's service account takes (eks.amazonaws.com/role-arn)."
}
