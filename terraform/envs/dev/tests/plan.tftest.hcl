mock_provider "aws" {}

variables {
  bucket_name = "portfolio-private-bucket-example"
}

run "development_plan" {
  command = plan

  assert {
    condition     = output.bucket_name == var.bucket_name
    error_message = "The development configuration must expose the expected bucket name."
  }
}
