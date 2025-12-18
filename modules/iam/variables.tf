variable "environment" {
  description = "Environment name (dev/staging/prod)"
  type        = string
}

variable "app_bucket_name" {
  description = "Name of the S3 bucket for application data"
  type        = string
  default     = ""
}

variable "tags" {
  description = "Common tags applied to all resources"
  type        = map(string)
  default     = {}
}
