#!/bin/bash

# Update system
yum update -y

# Install Apache web server
yum install -y httpd

# Start Apache
systemctl start httpd
systemctl enable httpd

# Create a simple web page
cat > /var/www/html/index.html <<EOF
<!DOCTYPE html>
<html>
<head>
    <title>AWS Instance Info</title>
    <style>
        body { font-family: Arial, sans-serif; margin: 40px; background: #f4f4f4; }
        .container { background: white; padding: 30px; border-radius: 10px; box-shadow: 0 2px 4px rgba(0,0,0,0.1); }
        h1 { color: #FF9900; }
        .info { margin: 10px 0; padding: 10px; background: #f9f9f9; border-left: 4px solid #FF9900; }
    </style>
</head>
<body>
    <div class="container">
        <h1>AWS Web Server</h1>
        <div class="info"><strong>Instance ID:</strong> $(ec2-metadata --instance-id | cut -d " " -f 2)</div>
        <div class="info"><strong>Instance Type:</strong> $(ec2-metadata --instance-type | cut -d " " -f 2)</div>
        <div class="info"><strong>Availability Zone:</strong> $(ec2-metadata --availability-zone | cut -d " " -f 2)</div>
        <div class="info"><strong>Private IP:</strong> $(ec2-metadata --local-ipv4 | cut -d " " -f 2)</div>
        <div class="info"><strong>Public IP:</strong> $(ec2-metadata --public-ipv4 | cut -d " " -f 2)</div>
    </div>
</body>
</html>
EOF

# Install CloudWatch monitoring scripts (optional)
yum install -y amazon-cloudwatch-agent

# Install stress testing tool for CPU/Memory testing
yum install -y stress

