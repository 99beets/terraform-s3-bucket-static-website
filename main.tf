# Create the S3 Bucket

resource "aws_s3_bucket" "static_website" {
    bucket = "tf-static-website-99beets" # Bucket name must be globally unique.
}

# Allow the bucket to be publicly accessible

resource "aws_s3_bucket_public_access_block" "public_access" {
    bucket = aws_s3_bucket.static_website.id
    block_public_acls = false
    block_public_policy = false
    ignore_public_acls = false
    restrict_public_buckets = false
}

# Policy to allow public read access

resource "aws_s3_bucket_policy" "public_read" {
    bucket = aws_s3_bucket.static_website.id

    depends_on = [ aws_s3_bucket_public_access_block.public_access ]

    policy = jsonencode(
        {
            Version = "2012-10-17"
            Statement = [
                {
                    Sid = "PublicReadObject",
                    Effect = "Allow"
                    Principal = "*"
                    Action = ["s3:GetObject"],
                    Resource = ["${aws_s3_bucket.static_website.arn}/*"]
                }
            ]
        }
    )

}

# Upload the files to the bucket automatically from the local website/ folder

resource "aws_s3_object" "website_files" {
    for_each = fileset("${path.module}/website", "**")

    bucket = aws_s3_bucket.static_website.id
    key = each.value
    source = "${path.module}/website/${each.value}"
    content_type = lookup(
        {
            ".html" = "text/html",
            ".css" = "text/css",
            ".js" = "application/javascript"
        }, regex("\\.[^.]+$", each.value),"text/plain"
    )
  
}

# Configure the bucket as a static website

resource "aws_s3_bucket_website_configuration" "static_website_config" {
  bucket = aws_s3_bucket.static_website.id

  index_document {
    suffix = "index.html" # Entry point of the website.
  }

  error_document {
    key = "error.html" # Error file returned when page is not found.
  }


}

# Output the bucket's URL

output "website_url" {
  description = "The public URL of the website"
  value = "aws_s3_bucket_website_configuration.static_website_config.website_endpoint"
}