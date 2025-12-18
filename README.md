# Terraform Atlas

**Production-Grade Multi-Environment Infrastructure Platform**

A production-ready, multi-environment AWS infrastructure platform built with Terraform, emphasizing state safety, modular design, zero-trust networking, and refactor-safe IaC.

---

## 🎯 Project Outcome

This project demonstrates the ability to **design, operate, refactor, and debug a production Terraform platform safely across environments** — not just "knowing Terraform," but mastering it as a state reconciliation engine.

---

## 🏗️ What This Project Proves

### A. Terraform Engine Mastery
- ✅ Remote state management with S3 + DynamoDB locking
- ✅ Per-environment state isolation without workspace confusion
- ✅ Safe state migration (local → S3) without infrastructure destruction
- ✅ Recovery from stale locks, partial applies, and wrong backend paths
- ✅ Understanding Terraform as a state reconciliation engine, not just a CLI tool

### B. Infrastructure Design (Production-Grade)
- ✅ VPC as root dependency with proper subnet separation (multi-AZ)
- ✅ Zero-trust security architecture: ALB → App → DB
- ✅ Load balancer as traffic contract
- ✅ Compute layer as ephemeral and replaceable
- ✅ Data layers as protected and durable
- ✅ Blast radius and dependency graph thinking

### C. Module & Refactor Safety
- ✅ Refactor-safe module architecture
- ✅ Resource renaming without recreation
- ✅ Safe resource movement across modules using `terraform state mv`
- ✅ Clean infrastructure import capabilities
- ✅ Understanding what must never change vs. what can change often

### D. Real-World Debugging
- ✅ ASG draining loops resolution
- ✅ ALB unhealthy target debugging
- ✅ Region-specific AMI failure handling
- ✅ Silent user-data failure detection
- ✅ Dependency cycle resolution in security groups
- ✅ Known-after-apply understanding

### E. Platform Thinking
- ✅ Infrastructure as a platform, not a script
- ✅ Designed for future extensibility and team collaboration
- ✅ Cost-aware architecture
- ✅ Built-in observability
- ✅ Protection against accidental destruction
- ✅ CI/CD ready

---

## 📁 Project Structure

```
terraform-atlas/
├── environments/
│   ├── dev/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── backend.hcl
│   ├── staging/
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   ├── outputs.tf
│   │   └── backend.hcl
│   └── prod/
│       ├── main.tf
│       ├── variables.tf
│       ├── outputs.tf
│       └── backend.hcl
│
├── modules/
│   ├── backend/          # S3 + DynamoDB for state management
│   ├── vpc/              # VPC with public/private subnets, NAT Gateway
│   ├── security/         # Security groups with zero-trust architecture
│   ├── iam/              # IAM roles and policies (least privilege)
│   ├── alb/              # Application Load Balancer with HTTPS
│   ├── compute/          # Auto Scaling Groups with launch templates
│   ├── database/         # RDS with encryption and backups
│   ├── storage/          # S3 buckets with lifecycle policies
│   ├── monitoring/       # CloudWatch logs, metrics, and alarms
│   └── networking/       # VPC endpoints, flow logs, NACLs
│
├── globals/
│   ├── providers.tf      # Provider configuration reference
│   ├── versions.tf       # Version constraints reference
│   └── locals.tf         # Common locals and configurations
│
├── .gitignore
└── README.md
```

---

## 🔧 Architecture Overview

```
Internet
   ↓
Application Load Balancer (Public Subnets)
   ↓
Auto Scaling Group (Private Subnets)
   ↓
RDS Database (Private Subnets)
```

### Key Components:

1. **VPC Layer**: Custom VPC with multi-AZ public/private subnets, Internet Gateway, NAT Gateway
2. **Security Layer**: Zero-trust security groups (ALB → App → DB), no public EC2/RDS access
3. **Compute Layer**: Auto Scaling Groups with launch templates, health checks, zero-downtime updates
4. **Load Balancing**: ALB with HTTPS support, health checks, path-based routing
5. **Database Layer**: RDS PostgreSQL with encryption, automated backups, Multi-AZ (staging/prod)
6. **Storage Layer**: S3 buckets with versioning, lifecycle policies, encryption
7. **Monitoring**: CloudWatch logs, metrics, alarms, SNS notifications, dashboards
8. **IAM**: EC2 instance profiles with SSM access (no SSH in prod)
9. **Networking**: VPC endpoints for S3/SSM, VPC Flow Logs

---

## 🚀 Getting Started

### Prerequisites

- Terraform >= 1.5.6
- AWS CLI configured with appropriate credentials
- An S3 bucket and DynamoDB table for remote state (create using `modules/backend`)

### Step 1: Create Backend Infrastructure

First, create the S3 bucket and DynamoDB table for state management:

```bash
cd environments/dev
# Edit backend.hcl and replace <yourname> with your unique identifier
# Then initialize without backend first
terraform init
terraform apply -target=module.backend  # If you add backend module to dev
```

**Note**: The backend module should be created separately or bootstrapped first.

### Step 2: Initialize Environment

```bash
cd environments/dev
terraform init -backend-config=backend.hcl
```

### Step 3: Plan and Apply

```bash
# Review the plan
terraform plan

# Apply (DO NOT USE terraform apply in production without review)
terraform apply
```

### Step 4: Access Your Infrastructure

```bash
# Get ALB DNS name
terraform output alb_dns_name

# Test the application
curl http://<alb-dns-name>
```

---

## 🔐 Security Best Practices

### Implemented Security Measures:

1. **State Security**
   - Remote state in S3 with encryption
   - State locking with DynamoDB
   - Versioning enabled on state bucket

2. **Network Security**
   - Zero-trust security group architecture
   - No public access to EC2 instances or databases
   - NAT Gateway for private subnet internet access
   - VPC Flow Logs for network monitoring

3. **Data Security**
   - RDS encryption at rest
   - S3 bucket encryption
   - Database credentials stored in SSM Parameter Store (SecureString)
   - No hardcoded credentials

4. **Access Control**
   - IAM roles with least privilege
   - SSM Session Manager for EC2 access (no SSH keys)
   - Separation of duties

5. **Operational Security**
   - Deletion protection on production resources
   - Automated backups with retention policies
   - Multi-AZ deployment for high availability
   - CloudWatch alarms for anomaly detection

---

## 🌍 Multi-Environment Strategy

### Environment Differences:

| Feature | Dev | Staging | Prod |
|---------|-----|---------|------|
| VPC CIDR | 10.0.0.0/16 | 10.1.0.0/16 | 10.2.0.0/16 |
| Instance Type | t2.micro | t2.small | t3.medium |
| ASG Min/Max | 1/2 | 2/6 | 3/10 |
| RDS Instance | db.t3.micro | db.t3.small | db.r6g.large |
| Multi-AZ | No | Yes | Yes |
| Backup Retention | 7 days | 14 days | 30 days |
| Deletion Protection | No | Yes | Yes |
| Performance Insights | No | No | Yes |

### Creating a New Environment:

```bash
# Copy an existing environment
cp -r environments/staging environments/uat

# Update the following files:
# - main.tf (environment variable)
# - variables.tf (default values)
# - backend.hcl (state key path)

# Initialize and apply
cd environments/uat
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

**Time to create new environment: < 15 minutes** ✅

---

## 🔄 Refactoring & State Management

### Safe Refactoring Examples:

#### Renaming a Resource Without Destruction

```bash
# Move resource in state
terraform state mv module.vpc.aws_subnet.public module.vpc.aws_subnet.public_subnet

# Update code to match
# Run plan to verify no changes
terraform plan
```

#### Moving Resources Between Modules

```bash
# Move from one module to another
terraform state mv module.old.aws_instance.app module.new.aws_instance.app
```

#### Importing Existing Infrastructure

```bash
# Import existing VPC
terraform import module.vpc.aws_vpc.this vpc-12345678
```

#### Recovering from Failed Apply

```bash
# Check state
terraform show

# Refresh state
terraform refresh

# Targeted apply to fix specific resource
terraform apply -target=module.compute.aws_autoscaling_group.app
```

---

## 📊 Monitoring & Observability

### CloudWatch Alarms:

- **ALB Metrics**: Response time, 5xx errors, unhealthy hosts
- **EC2 Metrics**: CPU utilization, instance health
- **RDS Metrics**: CPU utilization, storage space, connections
- **Custom Dashboards**: Infrastructure overview

### SNS Notifications:

Configure email alerts by setting the `alarm_email` variable:

```hcl
alarm_email = "ops-team@example.com"
```

### VPC Flow Logs:

Enable in production for network traffic analysis:

```hcl
enable_flow_logs = true
```

---

## 🧪 Testing & Validation

### Pre-Apply Checks:

```bash
# Validate syntax
terraform validate

# Format code
terraform fmt -recursive

# Security scan (optional)
tfsec .

# Cost estimation (optional)
infracost breakdown --path .
```

### Post-Apply Validation:

```bash
# Verify ALB health
aws elbv2 describe-target-health --target-group-arn <arn>

# Check ASG instances
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names <name>

# Test application
curl http://<alb-dns-name>
```

---

## 🐛 Common Issues & Solutions

### Issue: Stale Lock

```bash
# Force unlock (use with caution)
terraform force-unlock <lock-id>
```

### Issue: Known After Apply

Some values are only known after resources are created. This is expected behavior for:
- Resource IDs
- DNS names
- Auto-generated passwords

### Issue: Dependency Cycle

If you encounter a dependency cycle:
1. Review security group rules
2. Use `depends_on` explicitly
3. Separate resources into different modules

### Issue: ASG Instances Not Healthy

1. Check security group rules (ALB → App)
2. Verify user data script execution
3. Check target group health check path
4. Review CloudWatch logs

---

## 📚 Learning Outcomes

After completing this project, you can:

1. **Design** production Terraform architecture from scratch
2. **Predict** Terraform plan output before running
3. **Explain** state behavior and graph dependencies
4. **Refactor** live infrastructure safely
5. **Debug** real-world infrastructure issues
6. **Operate** multi-environment platforms
7. **Scale** to new environments quickly

---

## 🎓 Advanced Topics Covered

- [x] Remote state management
- [x] State locking and recovery
- [x] Module composition
- [x] Resource lifecycle management
- [x] Zero-trust networking
- [x] Secrets management
- [x] Multi-AZ deployment
- [x] Auto Scaling strategies
- [x] Load balancer configuration
- [x] Database backup strategies
- [x] CloudWatch monitoring
- [x] VPC endpoints
- [x] Flow logs
- [x] IAM least privilege
- [x] Infrastructure refactoring
- [x] State migration

---

## 🔮 Future Enhancements

- [ ] CI/CD pipeline integration (GitHub Actions / GitLab CI)
- [ ] Terraform Cloud / Enterprise integration
- [ ] Multi-region deployment
- [ ] Disaster recovery automation
- [ ] Infrastructure testing (Terratest)
- [ ] Policy as Code (OPA / Sentinel)
- [ ] Cost optimization automation
- [ ] Container orchestration (ECS / EKS)

---

## 📝 License

This project is for educational and demonstration purposes.

---

## 👤 Author

**Terraform Atlas** - Production-Grade Multi-Environment Infrastructure Platform

Built to demonstrate mastery of:
- Terraform state management
- AWS infrastructure design
- Production-grade IaC practices
- Zero-trust security architecture
- Refactor-safe module design

---

## 🙏 Acknowledgments

This project follows industry best practices from:
- HashiCorp Terraform Documentation
- AWS Well-Architected Framework
- Production IaC patterns from FAANG companies

---

**One-Line Summary:**

Built "Terraform Atlas": a production-grade, multi-environment Terraform platform demonstrating state safety, zero-trust AWS architecture, refactor-safe modules, and real-world infrastructure debugging.
