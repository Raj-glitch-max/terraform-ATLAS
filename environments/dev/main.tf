terraform {
  required_version = ">= 1.5.6"

  required_providers {
    aws = {
        source  = "hashicorp/aws"
        version = "~> 5.0"

    }
    
  }
}

provider "aws" {
  region = "ap-south-1"
}
module "vpc" {
    source = "../../modules/vpc"
    vpc_cidr = "10.0.0.0/16"
    public_subnet_cidrs = ["10.0.1.0/24", "10.0.2.0/24"]
    private_subnet_cidrs = ["10.0.3.0/24", "10.0.4.0/24"]
    availability_zones = ["ap-south-1a", "ap-south-1b"]
    environment = "dev"
    tags = {
      Project = "terraform-live"
      Environment = "dev"
    }
}
module "security" {
    source = "../../modules/security"
    vpc_id = module.vpc.vpc_id
    tags = {
      Project = "terraform-live"
      Environment = "dev"
    }
  
}
module "alb" {
    source = "../../modules/alb"
    vpc_id = module.vpc.vpc_id
    public_subnet_ids = module.vpc.public_subnet_ids
    alb_sg_id = module.security.alb_sg_id
    tags = {
      Project = "terraform-live"
      Environment = "dev"
    }
  
}
module "compute" {
    source = "../../modules/compute"
    
    private_subnet_ids = module.vpc.private_subnet_ids
    app_sg_id = module.security.app_sg_id
    target_group_arn = module.alb.target_group_arn
    tags = {
      Project = "terraform-live"
      Environment = "dev"
    }
  
}