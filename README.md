# AWS Classic Load Balancer Project

## Distributing HTTP Traffic Across Multiple EC2 Instances Using AWS Classic Load Balancer (CLB)

---

## Project Overview

This project demonstrates how to set up an **AWS Classic Load Balancer (CLB)** named **Demo-LB** to distribute incoming HTTP traffic across **three EC2 instances** (web-server-1, web-server-2, web-server-3) running in the **us-east-1 (N. Virginia)** region.

Each EC2 instance is configured with an **Apache HTTP Server** using a **User Data script** that runs automatically at launch. The Load Balancer performs **health checks** on all instances and routes traffic only to healthy targets — confirmed by observing different hostnames on browser refresh.

This project was completed as part of my **Cloud Learning Journey** to gain hands-on experience in:

- Launching and configuring multiple EC2 instances with User Data automation
- Understanding how Classic Load Balancers work in AWS
- Configuring health checks and listeners on a CLB
- Observing real-time traffic distribution across multiple instances
- Working with Security Groups for both EC2 and the Load Balancer

---

## Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 (Amazon Linux 2) | Virtual Servers — 3 instances (`t3.micro`) |
| AWS Classic Load Balancer | HTTP Traffic Distribution (Demo-LB) |
| Apache HTTP Server (httpd) | Web Server running on each EC2 instance |
| User Data Script (Bash) | Auto-configure Apache + HTML page on launch |
| Security Groups (Server-SG) | Firewall rules — HTTP (80), SSH (22), HTTPS (443) |
| AWS Management Console | Infrastructure setup and monitoring |

---

## Project Architecture

> [![Architecture Diagram](architecture/Architecture_Diagram.png)](architecture/Architecture_Diagram.png)

```
          User (Browser)
               ↓
           Internet
               ↓
   Classic Load Balancer — Demo-LB
        HTTP (Port 80)
      ↙        ↓        ↘
  EC2        EC2        EC2
Server-1   Server-2   Server-3
(Apache)   (Apache)   (Apache)
  AZ-A       AZ-B       AZ-C
```

---

## Implementation Steps

---

### Step 1 — Launch 3 EC2 Instances with User Data

Created **3 Amazon Linux 2** EC2 instances on AWS with the following configuration:

| Setting | Value |
|---|---|
| Instance Name | `Load-Balance` |
| Instance Type | `t3.micro` |
| OS | Amazon Linux 2 |
| Region | us-east-1 (N. Virginia) |
| Security Group | Server-SG |
| User Data | Apache install + custom HTML page |

**User Data Script used:**

```bash
#!/bin/bash

yum update -y
yum install httpd -y

systemctl start httpd
systemctl enable httpd

INSTANCE_ID=$(curl -s http://169.254.169.254/latest/meta-data/instance-id)

echo "<h1>Classic Load Balancer Demo</h1>
<h2>Server 1</h2>
<p>Instance ID: $INSTANCE_ID</p>" > /var/www/html/index.html
```

> [![EC2 Instances Running](screenshots/EC2_Instances.jpeg)](screenshots/EC2_Instances.jpeg)
> 📸 *All 3 EC2 instances in Running state — us-east-1 (N. Virginia)*

---

### Step 2 — Configure Security Group (Server-SG)

Created a Security Group named **Server-SG** with the following inbound rules to allow web traffic and management access:

| Rule | Protocol | Port | Purpose |
|---|---|---|---|
| HTTP | TCP | 80 | Web traffic from Load Balancer |
| SSH | TCP | 22 | Remote server management |

> [![Security Group Rules](screenshots/Security_Group_Rules.jpeg)](screenshots/Security_Group_Rules.jpeg)
> 📸 *Server-SG inbound rules — 5 permission entries configured*

---

### Step 3 — Create Classic Load Balancer (Demo-LB)

Navigated to **EC2 → Load Balancers → Create Load Balancer → Classic Load Balancer**.

**Configuration:**

| Setting | Value |
|---|---|
| Load Balancer Name | `Demo-LB` |
| Type | Classic |
| Scheme | Internet-facing |
| Listener | HTTP : 80 → HTTP : 80 |
| VPC | vpc-0fac2c26549f04277 |
| Region | us-east-1 |

> [![Load Balancer Dashboard](screenshots/Load_Balancer_Dashboard.jpeg)](screenshots/Load_Balancer_Dashboard.jpeg)
> 📸 *Demo-LB created — Classic type, visible in the Load Balancers dashboard*

---

### Step 4 — Configure Health Checks

Set up health checks so Demo-LB can continuously monitor the availability of all registered EC2 instances. Traffic is only sent to **healthy** instances.

**Health Check Settings:**

| Setting | Value |
|---|---|
| Ping Target | `HTTP:80/index.html` |
| Healthy Threshold | 10 consecutive successes |
| Unhealthy Threshold | 2 consecutive failures |
| Timeout | 2 seconds |
| Interval | 5 seconds |

> [![Health Check Configuration](screenshots/Health_Check.jpeg)](screenshots/Health_Check.jpeg)
> 📸 *Health check settings configured on Demo-LB — Ping target: HTTP:80/index.html*

---

### Step 5 — Register EC2 Instances with Demo-LB

Selected and registered all **3 EC2 instances** with the Classic Load Balancer.

After the health check interval passed, all instances showed **InService** status — confirming Apache was running correctly on each and health checks were passing.

---

### Step 6 — Access the Load Balancer DNS & Verify Traffic Distribution

Copied the **DNS Name** of the Classic Load Balancer and opened it in an Incognito browser window:

```
http://demo-lb-2005210605.us-east-1.elb.amazonaws.com
```

Refreshed the page multiple times and observed the hostname changing on each refresh — confirming the CLB is actively distributing traffic across all 3 instances in round-robin fashion.

**Refresh 1 → Hostname: ip-172-31-7-254.ec2.internal**

> [![Server Output 1](screenshots/Server_1_Output.jpeg)](screenshots/Server_1_Output.jpeg)
> 📸 *CLB routing request to Instance 1 — Hostname: ip-172-31-7-254.ec2.internal*

---

**Refresh 2 → Hostname: ip-172-31-2-16.ec2.internal**

> [![Server Output 2](screenshots/Server_2_Output.jpeg)](screenshots/Server_2_Output.jpeg)
> 📸 *CLB routing request to Instance 2 — Hostname: ip-172-31-2-16.ec2.internal*

---

**Refresh 3 → Hostname: ip-172-31-12-87.ec2.internal**

> [![Server Output 3](screenshots/Server_3_Output.jpeg)](screenshots/Server_3_Output.jpeg)
> 📸 *CLB routing request to Instance 3 — Hostname: ip-172-31-12-87.ec2.internal*

---

## ✅ Project Output

- 3 EC2 instances (`t3.micro`) launched and auto-configured with Apache via User Data
- Classic Load Balancer **Demo-LB** successfully created in us-east-1
- Security Group **Server-SG** configured with HTTP, SSH, HTTPS rules
- Health checks passing — all instances confirmed healthy
- CLB DNS accessible from browser — traffic distributed across all 3 instances
- Round-robin distribution confirmed: different hostnames returned on each refresh

---

## 🎯 Learning Outcomes

Through this project I learned:

- How **Classic Load Balancers** work and how to configure them in AWS
- How to automate EC2 instance configuration using **User Data scripts** (Bash)
- How **Health Checks** work in CLB — Ping target, intervals, thresholds
- How **Security Groups** must be correctly configured to allow HTTP traffic from the CLB
- How round-robin traffic distribution works in practice — observable by refreshing the browser
- How the CLB DNS serves as a single entry point for traffic hitting multiple backend servers
- End-to-end setup of a highly available, load-balanced architecture on AWS

---

## Author

**Aryanraje Dhokale**  
Cloud and DevOps Learner