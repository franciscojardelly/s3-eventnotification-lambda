variable "project_name" {
  description = "Project name used as a prefix for all resource names."
  type        = string
  nullable    = false
}

variable "environment" {
  description = "Deployment environment (dev, staging, prod)."
  type        = string
  nullable    = false

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "Must be one of: dev, staging, prod."
  }
}

variable "aws_region" {
  description = "AWS region where resources will be deployed."
  type        = string
  nullable    = false
}

variable "bucket_suffix" {
  description = "Suffix appended to the bucket name after the project and environment prefix."
  type        = string
  nullable    = false
}

variable "notification_prefix" {
  description = "S3 key prefix (directory path) that scopes the Lambda event notification trigger."
  type        = string
  default     = ""
}

variable "notification_suffix" {
  description = "S3 key suffix (file extension) that scopes the Lambda event notification trigger."
  type        = string
  default     = ""
}

variable "lambda_arn" {
  description = "ARN of the Lambda function to invoke on s3:ObjectCreated events. Leave empty to skip notification setup."
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "ARN of the KMS key for SSE-KMS encryption. Leave empty to use SSE-S3 (AES256)."
  type        = string
  default     = ""
}

variable "versioning_enabled" {
  description = "Whether to enable S3 bucket versioning."
  type        = bool
  default     = true
}

variable "force_destroy" {
  description = "Whether to delete all bucket objects when the bucket is destroyed. Set true only for non-production environments."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Additional tags to merge into all resources."
  type        = map(string)
  default     = {}
}
