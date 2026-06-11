# S3 Bucket Stack — Architecture

## Overview

This stack provisions a secure, production-ready S3 general-purpose bucket with an optional event notification that invokes a Lambda function when objects are created under a configured directory prefix.

The stack is parameterised via `environments/*.tfvars` so the same code is deployed identically across **dev**, **staging**, and **prod**, with only environment-specific values varying (bucket name, Lambda ARN, KMS key, `force_destroy`).

---

## Architecture Diagram

```
┌──────────────────────────────────────────────────────┐
│                   S3 Bucket Stack                    │
│                                                      │
│  ┌─────────────────────────────────────────────────┐ │
│  │  aws_s3_bucket                                  │ │
│  │  {project}-{env}-{suffix}                       │ │
│  │                                                 │ │
│  │  ├── public_access_block  (all blocked)         │ │
│  │  ├── ownership_controls   (BucketOwnerEnforced) │ │
│  │  ├── server_side_encryption (SSE-S3 / SSE-KMS)  │ │
│  │  ├── versioning           (Enabled)             │ │
│  │  └── bucket_policy        (deny non-SSL)        │ │
│  └───────────────────┬─────────────────────────────┘ │
│                      │ s3:ObjectCreated:*             │
│                      │ prefix: incoming/              │
│                      ▼                               │
│  ┌─────────────────────────────────────────────────┐ │
│  │  aws_s3_bucket_notification  (conditional)      │ │
│  │  + aws_lambda_permission                        │ │
│  └───────────────────┬─────────────────────────────┘ │
└──────────────────────┼───────────────────────────────┘
                       │ lambda:InvokeFunction
                       ▼
             ┌─────────────────────┐
             │   Lambda Function   │
             │  (external stack)   │
             └─────────────────────┘
```

---

## Resources

| Resource | Description |
|---|---|
| `aws_s3_bucket.this` | Main bucket. Name = `{project}-{env}-{suffix}`. |
| `aws_s3_bucket_public_access_block.this` | Blocks all public access (4 settings enabled). |
| `aws_s3_bucket_ownership_controls.this` | Enforces `BucketOwnerEnforced` — disables ACLs. |
| `aws_s3_bucket_server_side_encryption_configuration.this` | SSE-S3 (AES256) by default; SSE-KMS when `kms_key_arn` is set. |
| `aws_s3_bucket_versioning.this` | Versioning enabled. Keeps previous object versions on overwrite/delete. |
| `aws_s3_bucket_policy.this` | Bucket policy that denies all requests not using HTTPS (`aws:SecureTransport = false`). |
| `aws_lambda_permission.allow_s3` | Grants S3 permission to invoke the Lambda. Created only when `lambda_arn` is non-empty. |
| `aws_s3_bucket_notification.this` | Event notification that fires on `s3:ObjectCreated:*` for the configured prefix/suffix. Created only when `lambda_arn` is non-empty. |

---

## Security Controls

| Control | Implementation |
|---|---|
| No public access | `aws_s3_bucket_public_access_block` — all four settings `true` |
| Encryption at rest | SSE-S3 (AES256) minimum; SSE-KMS with bucket key when `kms_key_arn` is provided |
| Encryption in transit | Bucket policy denies requests where `aws:SecureTransport = false` |
| No ACLs | `BucketOwnerEnforced` disables S3 ACLs entirely |
| Versioning | Protects against accidental deletion and overwrites |
| Least-privilege invocation | `aws_lambda_permission` scoped to `source_arn` of this bucket only |

---

## Variables

| Variable | Type | Default | Description |
|---|---|---|---|
| `project_name` | `string` | — | Project name prefix. |
| `environment` | `string` | — | Environment: `dev`, `staging`, or `prod`. |
| `aws_region` | `string` | — | AWS region. |
| `bucket_suffix` | `string` | — | Suffix after the name prefix (e.g., `data-ingest`). |
| `notification_prefix` | `string` | `""` | Directory prefix that scopes the event trigger (e.g., `incoming/`). |
| `notification_suffix` | `string` | `""` | File extension suffix filter (e.g., `.csv`). |
| `lambda_arn` | `string` | `""` | Lambda ARN to notify. Empty = notification not created. |
| `kms_key_arn` | `string` | `""` | KMS key ARN for SSE-KMS. Empty = SSE-S3 (AES256). |
| `versioning_enabled` | `bool` | `true` | Enable versioning. |
| `force_destroy` | `bool` | `false` | Delete all objects on `terraform destroy`. Use `true` for dev only. |
| `tags` | `map(string)` | `{}` | Additional tags merged into all resources. |

---

## Outputs

| Output | Description |
|---|---|
| `this_s3_bucket_id` | Bucket name (used as ID for most AWS API calls). |
| `this_s3_bucket_arn` | Full ARN — use in IAM policies and other stacks. |
| `this_s3_bucket_region` | AWS region of the bucket. |
| `this_s3_bucket_domain_name` | Regional domain name (for SDK/endpoint configuration). |

---

## Linking the Lambda Notification

The notification is **conditional**: it is only created when `lambda_arn` is non-empty.

**To activate it after deploying the Lambda stack:**

1. Copy the Lambda ARN from the `lambda-scheduler-stack` outputs.
2. Paste it into the appropriate `environments/*.tfvars`:
   ```hcl
   lambda_arn = "arn:aws:lambda:us-east-1:123456789012:function:my-project-dev"
   ```
3. Re-run `terraform apply -var-file=environments/dev.tfvars`.

Terraform will create both `aws_lambda_permission` and `aws_s3_bucket_notification` in a single plan.

---

## Deployment

```bash
# Init
terraform init

# Plan
terraform plan -var-file=environments/dev.tfvars

# Apply
terraform apply -var-file=environments/dev.tfvars

# Destroy (dev only — force_destroy = true)
terraform destroy -var-file=environments/dev.tfvars
```

---

## Provider

| Provider | Version |
|---|---|
| `hashicorp/aws` | `~> 6.50` |
