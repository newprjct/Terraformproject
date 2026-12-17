data "aws_caller_identity" "current" {}
resource "aws_s3_bucket" "app" {
  bucket = lower("${var.app_name}-${var.environment}-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.name}")
  force_destroy = false
  tags = merge(local.tags, { Name = "${local.name}-data" })
}
resource "aws_s3_bucket_public_access_block" "app" {
  bucket = aws_s3_bucket.app.id
  block_public_acls = true
  block_public_policy = true
  ignore_public_acls = true
  restrict_public_buckets = true
}
resource "aws_s3_bucket_versioning" "app" {
  bucket = aws_s3_bucket.app.id
  versioning_configuration { status = "Enabled" }
}
resource "aws_s3_bucket_server_side_encryption_configuration" "app" {
  bucket = aws_s3_bucket.app.id
  rule { apply_server_side_encryption_by_default { sse_algorithm = "AES256" } }
}
resource "aws_s3_bucket_policy" "https_only" {
  bucket = aws_s3_bucket.app.id
  depends_on = [aws_s3_bucket_public_access_block.app]
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [{ Sid = "DenyInsecureTransport", Effect = "Deny", Principal = "*", Action = "s3:*", Resource = [aws_s3_bucket.app.arn, "${aws_s3_bucket.app.arn}/*"], Condition = { Bool = { "aws:SecureTransport" = "false" } } }]
  })
}
