# Application Data Bucket
resource "aws_s3_bucket" "app_data" {
  bucket = "${var.environment}-${var.app_bucket_name}"

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-${var.app_bucket_name}"
      "Environment" = var.environment
      "Purpose"     = "application-data"
    },
  )
}

resource "aws_s3_bucket_versioning" "app_data" {
  bucket = aws_s3_bucket.app_data.id

  versioning_configuration {
    status = var.enable_versioning ? "Enabled" : "Suspended"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "app_data" {
  bucket = aws_s3_bucket.app_data.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "app_data" {
  bucket = aws_s3_bucket.app_data.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Lifecycle Rules
resource "aws_s3_bucket_lifecycle_configuration" "app_data" {
  count  = var.enable_lifecycle_rules ? 1 : 0
  bucket = aws_s3_bucket.app_data.id

  rule {
    id     = "transition-to-ia"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    expiration {
      days = var.object_expiration_days
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }
  }

  rule {
    id     = "delete-incomplete-multipart-uploads"
    status = "Enabled"

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# Logging Bucket
resource "aws_s3_bucket" "logs" {
  count  = var.enable_logging ? 1 : 0
  bucket = "${var.environment}-${var.app_bucket_name}-logs"

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-${var.app_bucket_name}-logs"
      "Environment" = var.environment
      "Purpose"     = "logging"
    },
  )
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  count  = var.enable_logging ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  count  = var.enable_logging ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_lifecycle_configuration" "logs" {
  count  = var.enable_logging ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  rule {
    id     = "expire-old-logs"
    status = "Enabled"

    expiration {
      days = var.log_retention_days
    }
  }
}

# Enable logging for app data bucket
resource "aws_s3_bucket_logging" "app_data" {
  count  = var.enable_logging ? 1 : 0
  bucket = aws_s3_bucket.app_data.id

  target_bucket = aws_s3_bucket.logs[0].id
  target_prefix = "app-data-logs/"
}

# Optional: ALB Access Logs Bucket
resource "aws_s3_bucket" "alb_logs" {
  count  = var.enable_alb_logs ? 1 : 0
  bucket = "${var.environment}-alb-access-logs"

  tags = merge(
    var.tags,
    {
      "Name"        = "${var.environment}-alb-access-logs"
      "Environment" = var.environment
      "Purpose"     = "alb-logs"
    },
  )
}

resource "aws_s3_bucket_public_access_block" "alb_logs" {
  count  = var.enable_alb_logs ? 1 : 0
  bucket = aws_s3_bucket.alb_logs[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ALB logs bucket policy
data "aws_elb_service_account" "main" {
  count = var.enable_alb_logs ? 1 : 0
}

resource "aws_s3_bucket_policy" "alb_logs" {
  count  = var.enable_alb_logs ? 1 : 0
  bucket = aws_s3_bucket.alb_logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = data.aws_elb_service_account.main[0].arn
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.alb_logs[0].arn}/*"
      }
    ]
  })
}

resource "aws_s3_bucket_lifecycle_configuration" "alb_logs" {
  count  = var.enable_alb_logs ? 1 : 0
  bucket = aws_s3_bucket.alb_logs[0].id

  rule {
    id     = "expire-old-alb-logs"
    status = "Enabled"

    expiration {
      days = var.alb_log_retention_days
    }
  }
}
