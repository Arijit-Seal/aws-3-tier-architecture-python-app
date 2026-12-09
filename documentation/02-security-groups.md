# 02. Security Groups & Access Control Architecture

## Overview

Security across the three-tier architecture is enforced using **defense-in-depth** principles. Rather than allowing broad IPv4 CIDR ranges between internal layers, stateful **Security Groups (SGs)** reference upstream Security Group IDs directly. Administrative access is handled without public SSH exposure via **AWS Systems Manager (SSM) Session Manager**.

## 1. Security Group Chaining Matrix

All five Security Groups are provisioned inside `three-tier-ap-southeast-2-vpc` (`10.0.0.0/20`):

| Security Group Name | Attached Resource | Inbound Protocol & Port | Allowed Source | Outbound Rule | Purpose |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `three-tier-public-alb-sg` | `three-tier-public-alb` | HTTP `TCP 80`<br>HTTPS `TCP 443` (optional TLS) | `0.0.0.0/0` (Internet) | All traffic (`0.0.0.0/0`) | Public ingress entry point for end-user browser traffic |
| `three-tier-web-sg` | Web EC2 Instances (AZ-A & AZ-B) | HTTP `TCP 80` | `three-tier-public-alb-sg` | All traffic (`0.0.0.0/0`) | Ensures Web EC2 instances only accept traffic routed through the Public ALB |
| `three-tier-internal-alb-sg` | `three-tier-internal-alb` | HTTP `TCP 80` | `three-tier-web-sg` | All traffic (`0.0.0.0/0`) | Restricts Internal ALB access strictly to Nginx reverse proxies in the Web tier |
| `three-tier-app-sg` | App EC2 Instances (AZ-A & AZ-B) | Custom TCP `5000` | `three-tier-internal-alb-sg` | All traffic (`0.0.0.0/0`) | Protects private Gunicorn/Flask processes on port 5000 |
| `three-tier-db-sg` | Amazon RDS MySQL (`database-1`) | MySQL/Aurora `TCP 3306` | `three-tier-app-sg` | All traffic (`0.0.0.0/0`) | Isolates MySQL database traffic strictly to the Application tier |

## 2. Bastion-Less Instance Administration (IAM & SSM)

To eliminate the attack surface of open SSH ports (`TCP 22`), instances are managed via **AWS Systems Manager Session Manager**:

| Component | Configuration | Purpose |
| :--- | :--- | :--- |
| **IAM Instance Role** | Attached to Web & App EC2 instances | Grants AWS service permissions without storing static IAM keys on disk |
| **Managed Policy** | `AmazonSSMManagedInstanceCore` | Authorizes the SSM Agent on Ubuntu EC2 instances to register with Systems Manager |
| **Outbound Connectivity** | Public IGW (Web) / `three-tier-nat-az-a` (App) | Allows private EC2 instances to reach regional SSM endpoints over HTTPS (`TCP 443`) |

> **Fallback SSH Rule:** If temporary SSH access is ever required during debugging, restrict `TCP 22` solely to your trusted administrator IP (`<YOUR_IP>/32`) and remove the rule immediately afterward. Never expose `0.0.0.0/0` on port `22`, `5000`, or `3306`.

## 3. Verification Checklist

* [x] All 5 Security Groups created inside `three-tier-ap-southeast-2-vpc`.
* [x] Tier-to-tier inbound rules reference Security Group IDs rather than CIDR blocks.
* [x] Port `5000` (Flask) and Port `3306` (MySQL) have zero public internet ingress rules.
* [x] IAM role with `AmazonSSMManagedInstanceCore` attached to all EC2 instances.

## 4. Evidence Screenshots

*Place captured AWS Console screenshots inside `screenshots/vpc/` or `screenshots/ec2/` and link them below:*

* **Security Groups List & Inbound Rules:** `../screenshots/vpc/security-groups.png`
* **IAM Instance Profile & SSM Session:** `../screenshots/ec2/ssm-session.png`