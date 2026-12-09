# 03. Web Tier Deployment (EC2 & Nginx)

## Overview

The **Presentation (Web) Tier** serves the static HTML feedback form (`index.html`) to users and acts as a reverse proxy routing backend API calls to the internal application tier. Two EC2 instances are deployed across **`ap-southeast-2a`** and **`ap-southeast-2b`** for Multi-AZ high availability.

## 1. Web EC2 Instance Specifications

| Parameter | Web Instance A | Web Instance B |
| :--- | :--- | :--- |
| **Instance Name** | `three-tier-web-ec2-az-a` | `three-tier-web-ec2-az-b` |
| **Availability Zone** | `ap-southeast-2a` | `ap-southeast-2b` |
| **Subnet** | `three-tier-public-subnet-az-a` (`10.0.0.0/23`) | `three-tier-public-subnet-az-b` (`10.0.6.0/23`) |
| **AMI** | Ubuntu Server 22.04 / 24.04 LTS | Ubuntu Server 22.04 / 24.04 LTS |
| **Instance Type** | `t2.micro` / `t3.micro` | `t2.micro` / `t3.micro` |
| **Auto-Assign Public IP** | Enabled | Enabled |
| **Security Group** | `three-tier-web-sg` | `three-tier-web-sg` |
| **IAM Instance Profile** | SSM Managed Role (`AmazonSSMManagedInstanceCore`) | SSM Managed Role (`AmazonSSMManagedInstanceCore`) |

## 2. Nginx Installation & Frontend Deployment

Connect to each Web EC2 instance via **AWS Systems Manager Session Manager** and run the following commands:

```bash
# 1. Update packages and install Nginx + Git
sudo apt update && sudo apt install nginx git -y

# 2. Verify Nginx service is active
sudo systemctl enable nginx
sudo systemctl status nginx

# 3. Clone the source repository
git clone https://github.com/Vennilavanguvi/Three-Tier-Architecture.git

# 4. Deploy the frontend feedback form to Nginx web root
sudo cp Three-Tier-Architecture/index.html /usr/share/nginx/html/

# 5. Restart Nginx and verify locally
sudo systemctl restart nginx
curl -I http://localhost
```

## 3. Verification Checklist

* [x] `three-tier-web-ec2-az-a` launched in `ap-southeast-2a` and `three-tier-web-ec2-az-b` launched in `ap-southeast-2b`.
* [x] Nginx installed, enabled on boot, and serving `index.html` on port `80`.
* [x] `curl http://localhost` returns `HTTP/1.1 200 OK` on both instances.

## 4. Evidence Screenshots

*Place captured screenshots inside `screenshots/ec2/` and link them below:*

* **Web EC2 Instances Running:** `../screenshots/ec2/web-instances.png`
* **Nginx Service Status & Local Curl:** `../screenshots/ec2/nginx-status.png`