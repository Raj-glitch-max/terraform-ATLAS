terraform {
  required_version = ">= 1.5.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {}
}

provider "aws" {
  region = var.aws_region
}

# VPC Module
module "vpc" {
  source = "../../modules/vpc"

  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  environment          = var.environment

  tags = local.common_tags
}

# Security Module
module "security" {
  source = "../../modules/security"

  vpc_id = module.vpc.vpc_id
  tags   = local.common_tags
}

# IAM Module
module "iam" {
  source = "../../modules/iam"

  environment     = var.environment
  app_bucket_name = "${var.environment}-app-data"
  tags            = local.common_tags
}

# Storage Module
module "storage" {
  source = "../../modules/storage"

  environment             = var.environment
  app_bucket_name         = "app-data"
  enable_versioning       = true
  enable_lifecycle_rules  = true
  object_expiration_days  = 365
  enable_logging          = true
  log_retention_days      = 90
  enable_alb_logs         = true
  alb_log_retention_days  = 60

  tags = local.common_tags
}

# ALB Module
module "alb" {
  source = "../../modules/alb"

  vpc_id                     = module.vpc.vpc_id
  public_subnet_ids          = module.vpc.public_subnet_ids
  alb_sg_id                  = module.security.alb_sg_id
  certificate_arn            = var.certificate_arn
  health_check_path          = "/"
  enable_stickiness          = true
  enable_deletion_protection = true
  enable_path_routing        = true

  tags = local.common_tags
}

# Compute Module
module "compute" {
  source = "../../modules/compute"

  private_subnet_ids        = module.vpc.private_subnet_ids
  app_sg_id                 = module.security.app_sg_id
  target_group_arn          = module.alb.target_group_arn
  iam_instance_profile_name = module.iam.ec2_instance_profile_name
  instance_type             = "t3.medium"
  min_size                  = 3
  max_size                  = 10
  desired_capacity          = 3

  tags = local.common_tags
}

# Database Module
module "database" {
  source = "../../modules/database"

  environment                    = var.environment
  private_subnet_ids             = module.vpc.private_subnet_ids
  db_sg_id                       = module.security.db_sg_id
  db_name                        = "proddb"
  db_username                    = "dbadmin"
  engine                         = "postgres"
  engine_version                 = "15.4"
  instance_class                 = "db.r6g.large"
  allocated_storage              = 100
  max_allocated_storage          = 500
  storage_type                   = "gp3"
  parameter_group_family         = "postgres15"
  backup_retention_period        = 30
  multi_az                       = true
  deletion_protection            = true
  skip_final_snapshot            = false
  monitoring_interval            = 60
  performance_insights_enabled   = true

  tags = local.common_tags
}

# Monitoring Module
module "monitoring" {
  source = "../../modules/monitoring"

  environment                 = var.environment
  aws_region                  = var.aws_region
  log_retention_days          = 30
  alarm_email                 = var.alarm_email
  alb_arn_suffix              = split("/", module.alb.target_group_arn)[1]
  target_group_arn_suffix     = split(":", module.alb.target_group_arn)[5]
  asg_name                    = module.compute.asg_name
  db_instance_id              = module.database.db_instance_id
  alb_response_time_threshold = 0.5
  alb_5xx_threshold           = 3
  cpu_threshold               = 80
  enable_rds_alarms           = true
  enable_dashboard            = true

  tags = local.common_tags
}

# Networking Module (Advanced Features)
module "networking" {
  source = "../../modules/networking"

  environment         = var.environment
  aws_region          = var.aws_region
  vpc_id              = module.vpc.vpc_id
  vpc_cidr            = var.vpc_cidr
  public_subnet_ids   = module.vpc.public_subnet_ids
  private_subnet_ids  = module.vpc.private_subnet_ids
  route_table_ids     = []
  enable_flow_logs    = true
  enable_s3_endpoint  = true
  enable_ssm_endpoints = true

  tags = local.common_tags
}

# Locals
locals {
  common_tags = {
    Project     = "terraform-platform"
    Environment = var.environment
    ManagedBy   = "Terraform"
    CostCenter  = "Production"
  }
}
