mock_provider "aws" {}

variables {
  bucket_name = "portfolio-private-bucket-example"
}

run "private_bucket_security" {
  command = plan

  assert {
    condition     = aws_s3_bucket_public_access_block.site.block_public_acls && aws_s3_bucket_public_access_block.site.block_public_policy && aws_s3_bucket_public_access_block.site.ignore_public_acls && aws_s3_bucket_public_access_block.site.restrict_public_buckets
    error_message = "All four public access controls must be enabled."
  }

  assert {
    condition     = one(aws_s3_bucket_ownership_controls.site.rule).object_ownership == "BucketOwnerEnforced"
    error_message = "Object ownership must disable ACL-based access."
  }

  assert {
    condition     = one(aws_s3_bucket_versioning.site.versioning_configuration).status == "Enabled"
    error_message = "Versioning must be enabled."
  }

  assert {
    condition     = one(one(aws_s3_bucket_server_side_encryption_configuration.site.rule).apply_server_side_encryption_by_default).sse_algorithm == "aws:kms"
    error_message = "S3 must use KMS encryption."
  }

  assert {
    condition     = aws_kms_key.site.enable_key_rotation
    error_message = "The KMS key must support automatic rotation."
  }
}
