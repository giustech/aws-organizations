resource "aws_s3_bucket" "default" {
  bucket = var.name
}

resource "aws_s3_bucket_lifecycle_configuration" "prune_old_versions" {
  count  = (var.noncurrent_days > 0 && var.newer_noncurrent_versions > 0) || var.expiration_days > 0 ? 1 : 0
  bucket = aws_s3_bucket.default.id

  rule {
    id     = "expire-noncurrent"
    status = "Enabled"

    dynamic "expiration" {
      for_each = var.expiration_days > 0 ? [1] : []
      content {
        days = var.expiration_days
      }
    }

    dynamic "noncurrent_version_expiration" {
      for_each = var.noncurrent_days > 0 && var.newer_noncurrent_versions > 0 ? [1] : []
      content {
        noncurrent_days           = var.noncurrent_days
        newer_noncurrent_versions = var.newer_noncurrent_versions
      }
    }
  }
}

resource "aws_s3_bucket_versioning" "default" {
  count = var.noncurrent_days > 0 && var.newer_noncurrent_versions > 0 ? 1 : 0
  bucket   = aws_s3_bucket.default.id
  versioning_configuration {
    status = "Enabled"
  }
}
