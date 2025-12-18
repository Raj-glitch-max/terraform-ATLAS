# Common locals used across all environments
locals {
  # Project metadata
  project_name = "terraform-platform"
  owner        = "DevOps Team"
  
  # AWS Account and Region
  aws_account_id = data.aws_caller_identity.current.account_id
  aws_region     = data.aws_region.current.name

  # Common tags applied to all resources
  common_tags = {
    Project     = local.project_name
    ManagedBy   = "Terraform"
    Owner       = local.owner
    Terraform   = "true"
  }

  # Environment-specific configurations
  environment_configs = {
    dev = {
      instance_type         = "t2.micro"
      db_instance_class     = "db.t3.micro"
      min_size              = 1
      max_size              = 2
      multi_az              = false
      backup_retention_days = 7
      deletion_protection   = false
    }
    staging = {
      instance_type         = "t2.small"
      db_instance_class     = "db.t3.small"
      min_size              = 2
      max_size              = 6
      multi_az              = true
      backup_retention_days = 14
      deletion_protection   = true
    }
    prod = {
      instance_type         = "t3.medium"
      db_instance_class     = "db.r6g.large"
      min_size              = 3
      max_size              = 10
      multi_az              = true
      backup_retention_days = 30
      deletion_protection   = true
    }
  }

  # VPC CIDR blocks per environment
  vpc_cidrs = {
    dev     = "10.0.0.0/16"
    staging = "10.1.0.0/16"
    prod    = "10.2.0.0/16"
  }

  # Availability zones
  azs = {
    primary   = "${local.aws_region}a"
    secondary = "${local.aws_region}b"
  }
}

# Data sources for account and region info
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
