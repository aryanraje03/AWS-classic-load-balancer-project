#!/bin/bash

yum update -y
yum install httpd -y

systemctl start httpd
systemctl enable httpd

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)

echo "<h1>Classic Load Balancer Demo</h1>
<h2>Server 1</h2>
<p>Instance ID: $INSTANCE_ID</p>" > /var/www/html/index.html