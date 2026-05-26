output aws_s3_bucket {
  value = aws_s3_bucket.default
}

output aws_s3_bucket_lifecycle_configuration {
  value = aws_s3_bucket_lifecycle_configuration.prune_old_versions
}

output aws_s3_bucket_versioning {
  value = aws_s3_bucket_versioning.default
}