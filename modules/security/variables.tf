variable "vpc_id" {
    description = "The ID of the VPC"
    type        = string
    default     = ""

  
}
variable "tags" {
    description = "Common tags applied to all resources"
    type        = map(string)
    default     = {}

  
}
