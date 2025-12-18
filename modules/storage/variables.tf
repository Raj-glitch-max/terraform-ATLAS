variable "environment" {
  description = "Environment name (dev/staging/prod)"
  type        = string
}

variable "app_bucket_name" {
  description = "Base name for the application S3 bucket"
  type        = string
  default     = "app-data"
}

variable "enable_versioning" {
  description = "Enable versioning for the app data bucket"
  type        = bool
  default     = true
}

variable "enable_lifecycle_rules" {
  description = "Enable lifecycle rules for cost optimization"
  type        = bool
  default     = true
}

variable "object_expiration_days" {
  description = "Number of days before objects expire"
  type        = number
  default     = 365
}

variable "enable_logging" {
  description = "Enable S3 access logging"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "Number of days to retain S3 access logs"
  type        = number
  default     = 90
}

variable "enable_alb_logs" {
  description = "Create bucket for ALB access logs"
  type        = bool
  default     = false
}

variable "alb_log_retention_days" {
  description = "Number of days to retain ALB access logs"
  type        = number
  default     = 30
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
