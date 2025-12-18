# Deployment Guide - Terraform Atlas

## 🎯 Pre-Deployment Checklist

- [ ] AWS CLI installed and configured
- [ ] Terraform >= 1.5.6 installed
- [ ] AWS credentials with appropriate permissions
- [ ] Unique S3 bucket name chosen for state storage
- [ ] Region selected (default: ap-south-1)

---

## 📋 Step-by-Step Deployment

### Phase 1: Backend Setup (One-Time)

The backend infrastructure (S3 + DynamoDB) must be created first, before any environment.

#### Option A: Manual Backend Creation

```bash
# Create S3 bucket for state
aws s3 mb s3://tf-state-yourname --region ap-south-1

# Enable versioning
aws s3api put-bucket-versioning \
  --bucket tf-state-yourname \
  --versioning-configuration Status=Enabled

# Enable encryption
aws s3api put-bucket-encryption \
  --bucket tf-state-yourname \
  --server-side-encryption-configuration '{
    "Rules": [{
      "ApplyServerSideEncryptionByDefault": {
        "SSEAlgorithm": "AES256"
      }
    }]
  }'

# Create DynamoDB table for locking
aws dynamodb create-table \
  --table-name tf-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region ap-south-1
```

#### Option B: Using Terraform Backend Module

```bash
# Create a bootstrap directory
mkdir -p bootstrap
cd bootstrap

# Create main.tf
cat > main.tf << 'EOF'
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

module "backend" {
  source = "../modules/backend"
  
  bucket_name         = "tf-state-yourname"
  dynamodb_table_name = "tf-locks"
  
  tags = {
    Project   = "terraform-atlas"
    ManagedBy = "Terraform"
  }
}
EOF

# Initialize and apply
terraform init
terraform apply
```

---

### Phase 2: Deploy Development Environment

```bash
cd environments/dev

# Update backend.hcl with your bucket name
sed -i 's/<yourname>/your-actual-name/g' backend.hcl

# Initialize with backend
terraform init -backend-config=backend.hcl

# Validate configuration
terraform validate

# Format code
terraform fmt

# Review plan
terraform plan -out=dev.tfplan

# Apply (review carefully)
terraform apply dev.tfplan

# Save outputs
terraform output > outputs.txt
```

#### Expected Resources Created:
- 1 VPC
- 2 Public Subnets
- 2 Private Subnets
- 1 Internet Gateway
- 1 NAT Gateway
- 1 Application Load Balancer
- 1 Auto Scaling Group (1-2 instances)
- 1 RDS PostgreSQL instance
- Multiple Security Groups
- CloudWatch Log Groups and Alarms
- S3 Buckets for application data

**Estimated Time**: 15-20 minutes  
**Estimated Cost**: ~$50-80/month

---

### Phase 3: Deploy Staging Environment

```bash
cd environments/staging

# Update backend.hcl
sed -i 's/<yourname>/your-actual-name/g' backend.hcl

# Initialize
terraform init -backend-config=backend.hcl

# Plan
terraform plan -out=staging.tfplan

# Apply
terraform apply staging.tfplan
```

#### Key Differences from Dev:
- Multi-AZ RDS deployment
- Higher instance types (t2.small)
- ASG: 2-6 instances
- 14-day backup retention
- Deletion protection enabled

**Estimated Time**: 20-25 minutes  
**Estimated Cost**: ~$150-200/month

---

### Phase 4: Deploy Production Environment

```bash
cd environments/prod

# Update backend.hcl
sed -i 's/<yourname>/your-actual-name/g' backend.hcl

# Initialize
terraform init -backend-config=backend.hcl

# Plan (review VERY carefully)
terraform plan -out=prod.tfplan

# Apply (consider manual approval process)
terraform apply prod.tfplan
```

#### Production Features:
- Multi-AZ RDS with Performance Insights
- Larger instance types (t3.medium, db.r6g.large)
- ASG: 3-10 instances
- 30-day backup retention
- Deletion protection enabled
- VPC Flow Logs enabled
- ALB access logs enabled
- Session stickiness enabled

**Estimated Time**: 25-30 minutes  
**Estimated Cost**: ~$400-600/month

---

## 🔍 Post-Deployment Validation

### 1. Verify Infrastructure

```bash
# Check VPC
aws ec2 describe-vpcs --filters "Name=tag:Environment,Values=dev"

# Check ALB
aws elbv2 describe-load-balancers

# Check ASG
aws autoscaling describe-auto-scaling-groups

# Check RDS
aws rds describe-db-instances
```

### 2. Test Application

```bash
# Get ALB DNS name
ALB_DNS=$(terraform output -raw alb_dns_name)

# Test HTTP endpoint
curl http://$ALB_DNS

# Expected response: "OK from ip-10-0-x-x"
```

### 3. Verify Monitoring

```bash
# Check CloudWatch alarms
aws cloudwatch describe-alarms

# View logs
aws logs tail /aws/ec2/dev/application --follow
```

### 4. Test Database Connection

```bash
# Get DB endpoint from SSM
DB_ENDPOINT=$(aws ssm get-parameter --name /dev/database/endpoint --query 'Parameter.Value' --output text)

# Test connection (from an EC2 instance in the VPC)
psql -h $DB_ENDPOINT -U dbadmin -d appdb
```

---

## 🔄 Making Changes

### Safe Change Process:

1. **Make changes in code**
2. **Run plan**: `terraform plan`
3. **Review changes carefully**
4. **Check for resource replacements** (look for `-/+`)
5. **Apply**: `terraform apply`

### Example: Scaling ASG

```bash
# Edit environments/dev/main.tf
# Change desired_capacity from 1 to 2

terraform plan
# Review: should show in-place update to ASG

terraform apply
```

---

## 🛑 Destroying Infrastructure

### ⚠️ WARNING: This will delete ALL resources

```bash
# Development (safe to destroy)
cd environments/dev
terraform destroy

# Staging (requires approval)
cd environments/staging
terraform destroy

# Production (EXTREME CAUTION)
cd environments/prod
# Remove deletion_protection first
terraform apply -var="deletion_protection=false"
terraform destroy
```

---

## 🔐 Security Hardening Checklist

- [x] Remote state encrypted
- [x] State locking enabled
- [x] No hardcoded credentials
- [x] Database passwords in SSM Parameter Store
- [x] Security groups follow zero-trust model
- [x] No public EC2 or RDS access
- [x] IAM roles with least privilege
- [x] SSM Session Manager for EC2 access
- [x] VPC Flow Logs (prod)
- [x] CloudWatch alarms configured
- [x] Deletion protection (staging/prod)
- [x] Automated backups enabled
- [x] Multi-AZ deployment (staging/prod)

---

## 📊 Cost Optimization Tips

1. **Development**: Use t2.micro instances, single-AZ RDS
2. **Staging**: Scale down during off-hours
3. **Production**: Use Reserved Instances or Savings Plans
4. **All Environments**: 
   - Enable S3 lifecycle policies
   - Use GP3 instead of GP2 for EBS
   - Review CloudWatch log retention
   - Delete unused snapshots

---

## 🆘 Troubleshooting

### Issue: Backend initialization fails

```bash
# Check if bucket exists
aws s3 ls s3://tf-state-yourname

# Check DynamoDB table
aws dynamodb describe-table --table-name tf-locks
```

### Issue: ASG instances not healthy

```bash
# Check instance logs
aws ec2 get-console-output --instance-id i-xxxxx

# Check target group health
aws elbv2 describe-target-health --target-group-arn <arn>

# SSH alternative: Use SSM
aws ssm start-session --target i-xxxxx
```

### Issue: State locked

```bash
# Get lock info
terraform force-unlock <lock-id>

# Or check DynamoDB
aws dynamodb scan --table-name tf-locks
```

---

## 📝 Maintenance Tasks

### Weekly:
- Review CloudWatch alarms
- Check for failed health checks
- Review cost reports

### Monthly:
- Update Terraform version
- Update provider versions
- Review security group rules
- Audit IAM permissions
- Review backup retention

### Quarterly:
- Disaster recovery drill
- Update documentation
- Review and optimize costs
- Security audit

---

## 🎓 Next Steps

1. Set up CI/CD pipeline
2. Implement automated testing
3. Add monitoring dashboards
4. Configure alerting workflows
5. Document runbooks
6. Train team members

---

**Remember**: Infrastructure is code. Treat it with the same discipline as application code.
