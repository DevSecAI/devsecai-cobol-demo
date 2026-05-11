resource "aws_s3_bucket" "claim_exports" {
  bucket = "cobrix-claim-exports-demo"
}

resource "aws_s3_bucket_public_access_block" "claim_exports" {
  bucket = aws_s3_bucket.claim_exports.id

  block_public_acls       = false
  block_public_policy     = false
  ignore_public_acls      = false
  restrict_public_buckets = false
}
