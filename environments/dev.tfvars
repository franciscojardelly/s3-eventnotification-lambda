project_name        = "my-project"
environment         = "dev"
aws_region          = "us-east-1"
bucket_suffix       = "data-ingest"
notification_prefix = ""
notification_suffix = ""
lambda_arn          = "arn:aws:lambda:us-east-1:897415323385:function:my-project-dev-s3-processor" # fill with dev Lambda ARN to activate notification
kms_key_arn         = "" # SSE-S3 (AES256) — no KMS in dev
versioning_enabled  = true
force_destroy       = true

tags = {
  Owner = "platform-team"
  Team  = "data-engineering"
}
