resource "aws_s3_bucket" "state_bucket" {
  bucket = "terraform-state-bucket-12a45"
  tags = {
    Name = "Terraform State Bucket"
  }
}

resource "aws_s3_object" "tfstate" {
  bucket = aws_s3_bucket.state_bucket.id
  key    = "terraform.tfstate"
  source = "./terraform.tfstate"
  etag = filemd5("./terraform.tfstate")
  depends_on = [aws_s3_bucket.state_bucket]
}