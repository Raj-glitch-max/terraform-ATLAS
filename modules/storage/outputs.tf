output "app_data_bucket_id" {
  description = "The name of the app data bucket"
  value       = aws_s3_bucket.app_data.id
}

output "app_data_bucket_arn" {
  description = "The ARN of the app data bucket"
  value       = aws_s3_bucket.app_data.arn
}

output "logs_bucket_id" {
  description = "The name of the logs bucket"
  value       = var.enable_logging ? aws_s3_bucket.logs[0].id : null
}

output "logs_bucket_arn" {
  description = "The ARN of the logs bucket"
  value       = var.enable_logging ? aws_s3_bucket.logs[0].arn : null
}

output "alb_logs_bucket_id" {
  description = "The name of the ALB logs bucket"
  value       = var.enable_alb_logs ? aws_s3_bucket.alb_logs[0].id : null
}

output "alb_logs_bucket_arn" {
  description = "The ARN of the ALB logs bucket"
  value       = var.enable_alb_logs ? aws_s3_bucket.alb_logs[0].arn : null
}
