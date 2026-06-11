output "this_s3_bucket_id" {
  description = "Name (ID) of the S3 bucket."
  value       = aws_s3_bucket.this.id
}

output "this_s3_bucket_arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.this.arn
}

output "this_s3_bucket_region" {
  description = "AWS region where the S3 bucket resides."
  value       = aws_s3_bucket.this.bucket_region
}

output "this_s3_bucket_domain_name" {
  description = "Regional domain name of the S3 bucket."
  value       = aws_s3_bucket.this.bucket_regional_domain_name
}
