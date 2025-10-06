# Terraform AWS Commands Guide

This guide provides all the commands you need to work with this Terraform configuration.

## Prerequisites

1. **Install Terraform**
   ```bash
   # macOS
   brew install terraform
   
   # Or download from https://www.terraform.io/downloads
   ```

2. **Configure AWS CLI**
   ```bash
   # Install AWS CLI
   brew install awscli
   
   # Configure credentials
   aws configure
   ```
   You'll need:
   - AWS Access Key ID
   - AWS Secret Access Key
   - Default region (e.g., us-east-1)
   - Default output format (json)

3. **Create EC2 Key Pair** (if you don't have one)
   ```bash
   aws ec2 create-key-pair --key-name my-key-pair --query 'KeyMaterial' --output text > my-key-pair.pem
   chmod 400 my-key-pair.pem
   ```

## Setup and Configuration

1. **Navigate to the project directory**
   ```bash
   cd aws-terraform-sample
   ```

2. **Create your terraform.tfvars file**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   
   # Edit the file with your values
   nano terraform.tfvars
   ```

## Core Terraform Commands

### Initialize Terraform
Initialize the working directory and download required providers:
```bash
terraform init
```

### Format Code
Format your Terraform files to canonical style:
```bash
terraform fmt
```

### Validate Configuration
Check if the configuration is valid:
```bash
terraform validate
```

### Plan Infrastructure Changes
Preview what Terraform will do before making changes:
```bash
terraform plan
```

Save the plan to a file:
```bash
terraform plan -out=tfplan
```

### Apply Infrastructure Changes
Create or update infrastructure:
```bash
# Interactive apply (asks for confirmation)
terraform apply

# Apply saved plan
terraform apply tfplan

# Auto-approve (no confirmation)
terraform apply -auto-approve
```

### Show Current State
View current state of infrastructure:
```bash
terraform show
```

### List All Resources
```bash
terraform state list
```

### Show Specific Resource
```bash
terraform state show aws_instance.web_small[0]
terraform state show aws_s3_bucket.main
```

### View Outputs
```bash
# All outputs
terraform output

# Specific output
terraform output s3_bucket_name
terraform output load_balancer_url
```

### Refresh State
Sync Terraform state with real infrastructure:
```bash
terraform refresh
```

### Destroy Infrastructure
Delete all resources:
```bash
# Interactive destroy
terraform destroy

# Auto-approve
terraform destroy -auto-approve

# Destroy specific resource
terraform destroy -target=aws_instance.web_small[0]
```

## Working with Variables

### Override Variables at Runtime
```bash
terraform apply -var="project_name=myapp" -var="web_small_count=2"
```

### Using Variable Files
```bash
terraform apply -var-file="production.tfvars"
```

## Working with Workspaces
Workspaces allow you to manage multiple environments:
```bash
# List workspaces
terraform workspace list

# Create new workspace
terraform workspace new staging

# Switch workspace
terraform workspace select staging

# Show current workspace
terraform workspace show
```

## State Management

### Backup State
```bash
cp terraform.tfstate terraform.tfstate.backup
```

### Remote State (S3 Backend)
Add to your main.tf:
```hcl
terraform {
  backend "s3" {
    bucket = "my-terraform-state-bucket"
    key    = "terraform.tfstate"
    region = "us-east-1"
  }
}
```

Then migrate:
```bash
terraform init -migrate-state
```

### Import Existing Resources
```bash
terraform import aws_instance.web_small[0] i-1234567890abcdef0
```

## Resource Targeting

### Apply to Specific Resources
```bash
terraform apply -target=aws_s3_bucket.main
terraform apply -target=aws_instance.web_small
```

### Destroy Specific Resources
```bash
terraform destroy -target=aws_instance.web_large[0]
```

## Debugging and Troubleshooting

### Enable Debug Logging
```bash
export TF_LOG=DEBUG
terraform apply

# Or for specific log levels: TRACE, DEBUG, INFO, WARN, ERROR
export TF_LOG=TRACE

# Save logs to file
export TF_LOG_PATH=./terraform.log
```

### Disable Logging
```bash
unset TF_LOG
unset TF_LOG_PATH
```

### Graph Visualization
```bash
# Generate dependency graph
terraform graph | dot -Tpng > graph.png

# Or use online viewer
terraform graph > graph.dot
# Upload to http://www.webgraphviz.com/
```

## AWS-Specific Commands

### Check S3 Bucket Contents
```bash
# Get bucket name from Terraform
BUCKET_NAME=$(terraform output -raw s3_bucket_name)

# List bucket contents
aws s3 ls s3://$BUCKET_NAME/

# Upload file to bucket
aws s3 cp myfile.txt s3://$BUCKET_NAME/

# Download file from bucket
aws s3 cp s3://$BUCKET_NAME/myfile.txt ./
```

### Connect to EC2 Instances
```bash
# Get instance IP
INSTANCE_IP=$(terraform output -json web_small_public_ips | jq -r '.[0]')

# SSH to instance
ssh -i my-key-pair.pem ec2-user@$INSTANCE_IP
```

### Test Load Balancer
```bash
# Get load balancer URL
LB_URL=$(terraform output -raw load_balancer_url)

# Test with curl
curl $LB_URL

# Or open in browser
open $LB_URL
```

### Check RDS Endpoint
```bash
RDS_ENDPOINT=$(terraform output -raw rds_endpoint)
echo "Database endpoint: $RDS_ENDPOINT"
```

### Monitor EC2 CPU and Memory
```bash
# SSH to instance first, then:
# Check CPU
top

# Check memory
free -h

# Stress test CPU (2 workers for 60 seconds)
stress --cpu 2 --timeout 60

# Stress test memory (consume 512MB)
stress --vm 1 --vm-bytes 512M --timeout 60
```

## CloudWatch Monitoring

### Get EC2 CPU Utilization
```bash
aws cloudwatch get-metric-statistics \
  --namespace AWS/EC2 \
  --metric-name CPUUtilization \
  --dimensions Name=InstanceId,Value=i-1234567890abcdef0 \
  --start-time 2024-01-01T00:00:00Z \
  --end-time 2024-01-01T23:59:59Z \
  --period 3600 \
  --statistics Average
```

## Cost Management

### Estimate Costs
```bash
# Use AWS Pricing Calculator
open https://calculator.aws/

# Or use infracost (third-party tool)
brew install infracost
infracost breakdown --path .
```

## Best Practices

1. **Always run plan before apply**
   ```bash
   terraform plan
   terraform apply
   ```

2. **Use version control**
   ```bash
   git init
   git add .
   git commit -m "Initial Terraform configuration"
   ```

3. **Never commit sensitive files**
   ```bash
   echo "*.tfstate" >> .gitignore
   echo "*.tfstate.backup" >> .gitignore
   echo "terraform.tfvars" >> .gitignore
   echo ".terraform/" >> .gitignore
   echo "*.pem" >> .gitignore
   ```

4. **Lock Terraform version**
   In your terraform block, specify version:
   ```hcl
   terraform {
     required_version = ">= 1.0"
   }
   ```

5. **Tag all resources**
   Already included in the configuration with project_name and environment tags.

## Cleanup

### Remove All Resources
```bash
terraform destroy -auto-approve
```

### Clean Local Files
```bash
rm -rf .terraform/
rm terraform.tfstate*
rm tfplan
```

## Quick Start Example

Complete workflow from scratch:
```bash
# 1. Navigate to directory
cd aws-terraform-sample

# 2. Configure variables
cp terraform.tfvars.example terraform.tfvars
nano terraform.tfvars

# 3. Initialize
terraform init

# 4. Validate
terraform validate

# 5. Plan
terraform plan

# 6. Apply
terraform apply

# 7. View outputs
terraform output

# 8. Test
curl $(terraform output -raw load_balancer_url)

# 9. When done, destroy
terraform destroy
```

## Instance Types Reference

| Size   | Instance Type | vCPU | RAM  | Use Case |
|--------|---------------|------|------|----------|
| Small  | t3.micro      | 2    | 1 GB | Development, testing |
| Medium | t3.small      | 2    | 2 GB | Small production apps |
| Large  | t3.medium     | 2    | 4 GB | Production workloads |

RDS Instance Types:
- db.t3.micro: 2 vCPU, 1 GB RAM
- db.t3.small: 2 vCPU, 2 GB RAM
- db.t3.medium: 2 vCPU, 4 GB RAM

## Support and Resources

- Terraform Documentation: https://www.terraform.io/docs
- AWS Provider Documentation: https://registry.terraform.io/providers/hashicorp/aws/latest/docs
- AWS CLI Documentation: https://docs.aws.amazon.com/cli/

