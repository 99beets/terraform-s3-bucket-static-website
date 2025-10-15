resource "aws_s3_bucket" "static_website" {
  bucket = "tf-static-website-99beets" # must be globally unique
}

resource "aws_s3_bucket_website_configuration" "static_website_config" {
  bucket = aws_s3_bucket.static_website.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }


}