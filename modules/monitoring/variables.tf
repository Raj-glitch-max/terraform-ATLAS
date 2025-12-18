variable "environment" {
  description = "Environment name (dev/staging/prod)"
  type        = string
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "ap-south-1"
}

variable "log_retention_days" {
  description = "CloudWatch log retention in days"
  type        = number
  default     = 7
}

variable "alarm_email" {
  description = "Email address for alarm notifications"
  type        = string
  default     = ""
}

variable "alb_arn_suffix" {
  description = "ARN suffix of the ALB for CloudWatch metrics"
  type        = string
  default     = ""
}

variable "target_group_arn_suffix" {
  description = "ARN suffix of the target group for CloudWatch metrics"
  type        = string
  default     = ""
}

variable "asg_name" {
  description = "Name of the Auto Scaling Group"
  type        = string
  default     = ""
}

variable "db_instance_id" {
  description = "RDS instance identifier"
  type        = string
  default     = ""
}

variable "alb_response_time_threshold" {
  description = "Threshold for ALB response time alarm (seconds)"
  type        = number
  default     = 1.0
}

variable "alb_5xx_threshold" {
  description = "Threshold for ALB 5xx errors"
  type        = number
  default     = 10
}

variable "cpu_threshold" {
  description = "Threshold for CPU utilization alarm (%)"
  type        = number
  default     = 80
}

variable "rds_cpu_threshold" {
  description = "Threshold for RDS CPU utilization alarm (%)"
  type        = number
  default     = 80
}

variable "rds_storage_threshold" {
  description = "Threshold for RDS free storage space (bytes)"
  type        = number
  default     = 10737418240 # 10 GB
}

variable "enable_rds_alarms" {
  description = "Enable RDS CloudWatch alarms"
  type        = bool
  default     = false
}

variable "enable_dashboard" {
  description = "Enable CloudWatch dashboard"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
