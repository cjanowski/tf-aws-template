output "vpc_id" {
  description = "VPC ID"
  value       = aws_vpc.main.id
}

output "public_subnet_ids" {
  description = "Public subnet IDs"
  value       = aws_subnet.public[*].id
}

output "private_subnet_ids" {
  description = "Private subnet IDs"
  value       = aws_subnet.private[*].id
}

output "s3_bucket_name" {
  description = "S3 bucket name"
  value       = aws_s3_bucket.main.id
}

output "s3_bucket_arn" {
  description = "S3 bucket ARN"
  value       = aws_s3_bucket.main.arn
}

output "web_small_instance_ids" {
  description = "Web small instance IDs"
  value       = aws_instance.web_small[*].id
}

output "web_small_public_ips" {
  description = "Web small instance public IPs"
  value       = aws_instance.web_small[*].public_ip
}

output "web_medium_instance_ids" {
  description = "Web medium instance IDs"
  value       = aws_instance.web_medium[*].id
}

output "web_medium_public_ips" {
  description = "Web medium instance public IPs"
  value       = aws_instance.web_medium[*].public_ip
}

output "web_large_instance_ids" {
  description = "Web large instance IDs"
  value       = aws_instance.web_large[*].id
}

output "web_large_public_ips" {
  description = "Web large instance public IPs"
  value       = aws_instance.web_large[*].public_ip
}

output "rds_endpoint" {
  description = "RDS endpoint"
  value       = aws_db_instance.main.endpoint
}

output "rds_database_name" {
  description = "RDS database name"
  value       = aws_db_instance.main.db_name
}

output "load_balancer_dns" {
  description = "Load balancer DNS name"
  value       = aws_lb.main.dns_name
}

output "load_balancer_url" {
  description = "Load balancer URL"
  value       = "http://${aws_lb.main.dns_name}"
}

output "instance_specifications" {
  description = "EC2 instance specifications"
  value = {
    small = {
      type   = "t3.micro"
      cpu    = "2 vCPU"
      memory = "1 GB RAM"
      count  = var.web_small_count
    }
    medium = {
      type   = "t3.small"
      cpu    = "2 vCPU"
      memory = "2 GB RAM"
      count  = var.web_medium_count
    }
    large = {
      type   = "t3.medium"
      cpu    = "2 vCPU"
      memory = "4 GB RAM"
      count  = var.web_large_count
    }
  }
}

