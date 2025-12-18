output "vpc_id" {
  description = "VPC ID"
  value       = module.vpc.vpc_id
}

output "alb_dns_name" {
  description = "ALB DNS name"
  value       = module.alb.alb_dns_name
}

output "db_endpoint" {
  description = "Database endpoint"
  value       = module.database.db_instance_endpoint
  sensitive   = true
}

output "app_bucket_name" {
  description = "Application S3 bucket name"
  value       = module.storage.app_data_bucket_id
}

output "monitoring_dashboard" {
  description = "CloudWatch dashboard name"
  value       = module.monitoring.dashboard_name
}

output "vpc_flow_logs" {
  description = "VPC Flow Logs log group"
  value       = module.networking.flow_logs_log_group_name
}
