# Where Langfuse keeps raw events, media uploads and batch exports: one private S3 bucket, and the role Langfuse's pods
# take to use it (IRSA: the cluster's OIDC provider vouches for the langfuse service account). No access key exists.
# Nothing in the bucket is public; browsers get short-lived signed links, so it answers cross-origin requests from
# Langfuse's own address only.

data "aws_partition" "current" {}
data "aws_caller_identity" "current" {}

locals {
  name   = "langfuse-${var.install_id}"
  bucket = "${local.name}-data"
  arn    = "arn:${data.aws_partition.current.partition}"

  # Built from the name, known before apply, so the plan the customer approves shows exactly what the role allows.
  bucket_arn = "${local.arn}:s3:::${local.bucket}"
  app_boundary_arn = "${local.arn}:iam::${data.aws_caller_identity.current.account_id}:policy/${local.name}-app-boundary"

  bucket_statements = [
    {
      Sid      = "ListItsBucket"
      Effect   = "Allow"
      Action   = ["s3:ListBucket"]
      Resource = local.bucket_arn
    },
    {
      Sid      = "ObjectsInItsBucket"
      Effect   = "Allow"
      Action   = ["s3:AbortMultipartUpload", "s3:DeleteObject", "s3:GetObject", "s3:PutObject"]
      Resource = "${local.bucket_arn}/*"
    },
  ]
}

resource "aws_s3_bucket" "data" {
  bucket = local.bucket

  # Removing the install removes the traces with it, as it removes the databases.
  force_destroy = true
}

resource "aws_s3_bucket_ownership_controls" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_public_access_block" "data" {
  bucket                  = aws_s3_bucket.data.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_cors_configuration" "data" {
  bucket = aws_s3_bucket.data.id

  cors_rule {
    allowed_headers = ["*"]
    allowed_methods = ["GET", "PUT", "HEAD"]
    allowed_origins = ["https://${var.domain_name}"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }
}

# The ceiling for every role this app makes: the install's AWS roles may create a role only with this boundary.
resource "aws_iam_policy" "app_boundary" {
  name        = "${local.name}-app-boundary"
  description = "The most any role the Langfuse install makes may do."
  policy      = jsonencode({ Version = "2012-10-17", Statement = local.bucket_statements })
}

resource "aws_iam_role" "data" {
  depends_on = [aws_iam_policy.app_boundary]

  name                 = "${local.name}-data"
  description          = "The Langfuse pods: keep events, media and exports in their own bucket."
  permissions_boundary = local.app_boundary_arn

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Federated = var.oidc_provider_arn }
      Action    = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${var.oidc_provider}:sub" = "system:serviceaccount:${var.namespace}:${var.service_account}"
          "${var.oidc_provider}:aud" = "sts.amazonaws.com"
        }
      }
    }]
  })
}

resource "aws_iam_role_policy" "data" {
  name   = "langfuse-data"
  role   = aws_iam_role.data.name
  policy = jsonencode({ Version = "2012-10-17", Statement = local.bucket_statements })
}
