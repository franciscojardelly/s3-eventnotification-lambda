project_name        = "my-project"
environment         = "staging"
aws_region          = "us-east-1"
bucket_suffix       = "data-ingest"
notification_prefix = "incoming/"
notification_suffix = ""
lambda_arn          = "" # fill with staging Lambda ARN to activate notification
kms_key_arn         = "" # fill with staging KMS key ARN for SSE-KMS (optional)
versioning_enabled  = true
force_destroy       = false

tags = {
  Owner = "platform-team"
  Team  = "data-engineering"
}
