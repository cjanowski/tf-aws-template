# AWS Terraform Sample Configuration

This Terraform configuration creates a complete AWS infrastructure including:
- VPC with public and private subnets
- EC2 instances with different CPU/Memory configurations
- S3 bucket with versioning and encryption
- RDS MySQL database
- Application Load Balancer
- Security groups and networking

## Architecture Overview

### Network Components
- **VPC**: 10.0.0.0/16 CIDR block
- **Public Subnets**: 2 subnets across availability zones
- **Private Subnets**: 2 subnets for database
- **Internet Gateway**: For public internet access
- **Security Groups**: Separate for web and database tiers

### Compute Resources

#### EC2 Instances (with different CPU/Memory specs)
- **Small**: t3.micro (2 vCPU, 1GB RAM)
- **Medium**: t3.small (2 vCPU, 2GB RAM)
- **Large**: t3.medium (2 vCPU, 4GB RAM)

All instances come with:
- Apache web server pre-installed
- Instance metadata display page
- CloudWatch agent
- Stress testing tools

#### Load Balancer
- Application Load Balancer distributes traffic across instances
- Health checks on port 80
- Automatic failover

### Storage

#### S3 Bucket
- Versioning enabled
- Server-side encryption (AES256)
- Public access blocked
- Unique name with random suffix

#### RDS Database
- MySQL 8.0
- Automated backups (7-day retention)
- Configurable instance size
- Private subnet placement

## Prerequisites

1. **AWS Account** with appropriate permissions
2. **Terraform** >= 1.0 installed
3. **AWS CLI** configured with credentials
4. **EC2 Key Pair** for SSH access

## Quick Start

1. **Clone or navigate to this directory**
   ```bash
   cd aws-terraform-sample
   ```

2. **Create your configuration file**
   ```bash
   cp terraform.tfvars.example terraform.tfvars
   ```

3. **Edit terraform.tfvars with your values**
   ```bash
   nano terraform.tfvars
   ```
   
   Key settings:
   - `aws_region`: Your preferred AWS region
   - `project_name`: Unique name for your project
   - `key_pair_name`: Your EC2 key pair name
   - `db_password`: Secure database password
   - Instance counts based on your needs

4. **Initialize Terraform**
   ```bash
   terraform init
   ```

5. **Review the planned changes**
   ```bash
   terraform plan
   ```

6. **Apply the configuration**
   ```bash
   terraform apply
   ```

7. **Access your infrastructure**
   ```bash
   # Get the load balancer URL
   terraform output load_balancer_url
   
   # Get S3 bucket name
   terraform output s3_bucket_name
   
   # Get instance IPs
   terraform output web_small_public_ips
   ```

## Configuration Options

### Adjusting Instance Counts

Edit `terraform.tfvars`:
```hcl
web_small_count  = 2  # Number of t3.micro instances
web_medium_count = 1  # Number of t3.small instances
web_large_count  = 1  # Number of t3.medium instances
```

### Changing Instance Sizes

Edit `variables.tf` to modify instance types or add new sizes.

### Database Configuration

Adjust in `terraform.tfvars`:
```hcl
db_instance_class    = "db.t3.small"  # Upgrade to more CPU/RAM
db_allocated_storage = 100            # Increase storage
```

## Instance Specifications

| Size   | Type      | vCPU | RAM  | Storage | Cost/Month* |
|--------|-----------|------|------|---------|-------------|
| Small  | t3.micro  | 2    | 1 GB | 20 GB   | ~$10        |
| Medium | t3.small  | 2    | 2 GB | 30 GB   | ~$20        |
| Large  | t3.medium | 2    | 4 GB | 50 GB   | ~$40        |

*Approximate costs in us-east-1 region

## Testing

### Test Web Servers
```bash
# Via load balancer
curl $(terraform output -raw load_balancer_url)

# Direct instance access
curl http://$(terraform output -json web_small_public_ips | jq -r '.[0]')
```

### Test S3 Bucket
```bash
BUCKET=$(terraform output -raw s3_bucket_name)
echo "test" > test.txt
aws s3 cp test.txt s3://$BUCKET/
aws s3 ls s3://$BUCKET/
```

### SSH to Instance
```bash
ssh -i my-key-pair.pem ec2-user@$(terraform output -json web_small_public_ips | jq -r '.[0]')
```

### CPU Stress Test
```bash
# SSH to instance, then:
stress --cpu 2 --timeout 60
```

### Memory Stress Test
```bash
# SSH to instance, then:
stress --vm 1 --vm-bytes 512M --timeout 60
```

## Monitoring

### CloudWatch Metrics
All instances automatically send metrics to CloudWatch:
- CPU Utilization
- Network In/Out
- Disk Read/Write
- Status Checks

View in AWS Console: CloudWatch → Metrics → EC2

### Application Logs
```bash
# SSH to instance
ssh -i my-key-pair.pem ec2-user@<instance-ip>

# View Apache logs
sudo tail -f /var/log/httpd/access_log
sudo tail -f /var/log/httpd/error_log
```

## Maintenance

### Update Infrastructure
```bash
# Modify your .tf files or terraform.tfvars
terraform plan
terraform apply
```

### Scale Up/Down
```bash
# Edit terraform.tfvars, change counts
terraform apply
```

### Backup
```bash
# State file backup (do this before major changes)
cp terraform.tfstate terraform.tfstate.backup
```

## Cleanup

### Destroy All Resources
```bash
terraform destroy
```

### Selective Destroy
```bash
# Destroy only large instances
terraform destroy -target=aws_instance.web_large
```

## Cost Optimization Tips

1. **Use Spot Instances**: Modify instance configuration
2. **Right-size instances**: Start small, scale as needed
3. **Enable S3 Lifecycle Rules**: Archive old data
4. **Use RDS Reserved Instances**: For production
5. **Stop instances when not in use**: Development environments

## Security Best Practices

1. **Never commit sensitive files**:
   - terraform.tfvars (contains passwords)
   - .pem files (SSH keys)
   - terraform.tfstate (contains sensitive data)

2. **Restrict SSH access**:
   Edit security group to allow only your IP

3. **Use strong database passwords**:
   Minimum 16 characters with complexity

4. **Enable MFA**: On your AWS account

5. **Regular updates**: Keep AMIs and packages updated

## Troubleshooting

### Terraform init fails
```bash
# Clear cache and retry
rm -rf .terraform/
terraform init
```

### Apply fails due to quotas
Check AWS service quotas in console or:
```bash
aws service-quotas list-service-quotas --service-code ec2
```

### Can't connect to instances
- Check security group allows your IP
- Verify key pair name is correct
- Ensure instance is in public subnet

### S3 bucket name conflict
Bucket names must be globally unique. Change `project_name` in terraform.tfvars.

## File Structure

```
aws-terraform-sample/
├── main.tf                  # Main infrastructure configuration
├── variables.tf             # Variable definitions
├── outputs.tf              # Output definitions
├── terraform.tfvars.example # Example variables file
├── user_data.sh            # EC2 instance initialization script
├── .gitignore              # Git ignore rules
├── COMMANDS.md             # Detailed command reference
└── README.md               # This file
```

## Additional Resources

- [Terraform AWS Provider Docs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs)
- [AWS EC2 Instance Types](https://aws.amazon.com/ec2/instance-types/)
- [AWS Pricing Calculator](https://calculator.aws/)
- [COMMANDS.md](./COMMANDS.md) - Comprehensive command reference

## Support

For issues or questions:
1. Check [COMMANDS.md](./COMMANDS.md) for detailed usage
2. Review Terraform and AWS documentation
3. Check CloudWatch logs for runtime issues

## License

This is a sample configuration for educational purposes.

