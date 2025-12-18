output "flow_logs_log_group_name" {
  description = "Name of the VPC Flow Logs CloudWatch log group"
  value       = var.enable_flow_logs ? aws_cloudwatch_log_group.flow_logs[0].name : null
}

output "s3_endpoint_id" {
  description = "ID of the S3 VPC endpoint"
  value       = var.enable_s3_endpoint ? aws_vpc_endpoint.s3[0].id : null
}

output "dynamodb_endpoint_id" {
  description = "ID of the DynamoDB VPC endpoint"
  value       = var.enable_dynamodb_endpoint ? aws_vpc_endpoint.dynamodb[0].id : null
}

output "ssm_endpoint_ids" {
  description = "IDs of the SSM VPC endpoints"
  value = var.enable_ssm_endpoints ? {
    ssm          = aws_vpc_endpoint.ssm[0].id
    ssm_messages = aws_vpc_endpoint.ssm_messages[0].id
    ec2_messages = aws_vpc_endpoint.ec2_messages[0].id
  } : null
}

output "vpc_endpoints_sg_id" {
  description = "Security group ID for VPC endpoints"
  value       = var.enable_ssm_endpoints ? aws_security_group.vpc_endpoints[0].id : null
}
