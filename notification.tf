resource "aws_lambda_permission" "allow_s3" {
  count = var.lambda_arn != "" ? 1 : 0

  statement_id  = "AllowExecutionFromS3-${aws_s3_bucket.this.id}"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_arn
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.this.arn
}

resource "aws_s3_bucket_notification" "this" {
  count = var.lambda_arn != "" ? 1 : 0

  bucket = aws_s3_bucket.this.id

  lambda_function {
    id                  = "object-created-notification"
    lambda_function_arn = var.lambda_arn
    events              = ["s3:ObjectCreated:*"]
    filter_prefix       = var.notification_prefix
    filter_suffix       = var.notification_suffix
  }

  depends_on = [aws_lambda_permission.allow_s3]
}
