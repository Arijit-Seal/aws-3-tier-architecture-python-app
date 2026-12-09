# AWS Three-Tier Web Application Architecture

![AWS](https://img.shields.io/badge/AWS-ap--southeast--2-orange?logo=amazon-aws)
![Python](https://img.shields.io/badge/Python-3.x-blue?logo=python)
![Flask](https://img.shields.io/badge/Flask-Gunicorn-lightgrey?logo=flask)
![Nginx](https://img.shields.io/badge/Nginx-Reverse%20Proxy-green?logo=nginx)
![MySQL](https://img.shields.io/badge/Amazon%20RDS-MySQL-blue?logo=mysql)

A production-grade, highly available **Three-Tier Web Application** deployed on Amazon Web Services (**Asia Pacific Sydney — `ap-southeast-2`**). This project decouples the **Presentation (Web)**, **Application (Backend API)**, and **Persistence (Database)** layers across two Availability Zones (**`ap-southeast-2a`** and **`ap-southeast-2b`**) using custom VPC networking, chained Security Groups, dual Application Load Balancers, `systemd`-managed Gunicorn workers, and EC2 Auto Scaling.

---

## Architecture Overview

```text
                        [ Internet Users ]
                                │
                        HTTP :80 / HTTPS :443
                                ▼
               ┌─────────────────────────────────┐
               │   Internet-Facing Public ALB    │
               │     (three-tier-public-alb)     │
               └────────────────┬────────────────┘
                                │ HTTP :80
                 ┌──────────────┴──────────────┐
                 ▼                             ▼
       ┌───────────────────┐         ┌───────────────────┐
       │ Web EC2 (2a)      │         │ Web EC2 (2b)      │
       │ Nginx Reverse Prx │         │ Nginx Reverse Prx │
       └─────────┬─────────┘         └─────────┬─────────┘
                 └──────────────┬──────────────┘
                                │ HTTP :80 (/api/*)
               ┌────────────────▼────────────────┐
               │      Internal Application LB    │
               │    (three-tier-internal-alb)    │
               └────────────────┬────────────────┘
                                │ TCP :5000
                 ┌──────────────┴──────────────┐
                 ▼                             ▼
       ┌───────────────────┐         ┌───────────────────┐
       │ App EC2 (2a)      │         │ App EC2 (2b)      │
       │  Flask + Gunicorn │         │  Flask + Gunicorn │
       └─────────┬─────────┘         └─────────┬─────────┘
                 └──────────────┬──────────────┘
                                │ MySQL TCP :3306
                                ▼
                      ┌───────────────────┐
                      │  Amazon RDS MySQL │
                      │  database-1 (2b)  │
                      │   (feedbackdb)    │
                      └───────────────────┘
```

### Key Architectural Highlights
* **Multi-AZ Compute & Load Balancing:** Web and Application tiers are distributed across `ap-southeast-2a` and `ap-southeast-2b` behind Public and Internal ALBs to eliminate single points of failure.
* **Defense-in-Depth Security:** Tier-to-tier Security Group chaining ensures neither the Flask application (`5000`) nor MySQL (`3306`) is exposed to the public internet.
* **Bastion-Less Administration:** EC2 instances use IAM roles with `AmazonSSMManagedInstanceCore` for encrypted shell access via AWS Systems Manager Session Manager without opening port `22`.
* **Process Resilience:** Flask runs behind **Gunicorn** managed as a `systemd` service (`flaskapp.service`) for automatic startup on boot and crash recovery.
* **Horizontal Elasticity:** Launch Templates and Auto Scaling Groups (ASGs) scale Web and App tiers dynamically using a `60%` average CPU utilization target-tracking policy.

---

## Network & IPv4 CIDR Design

* **Region:** Asia Pacific (Sydney) — `ap-southeast-2`
* **VPC Name:** `three-tier-ap-southeast-2-vpc` (`10.0.0.0/20` — 4,096 total IPv4 addresses)
* **Internet Gateway:** `three-tier-igw`
* **NAT Gateway:** `three-tier-nat-az-a` (deployed in `three-tier-public-subnet-az-a` with Elastic IP)

| Subnet Name | Tier | Availability Zone | IPv4 CIDR | Usable IPs | Route Table |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `three-tier-public-subnet-az-a` | Web / Public ALB | `ap-southeast-2a` | `10.0.0.0/23` | 507 | `three-tier-public-rt` (`0.0.0.0/0` → IGW) |
| `three-tier-app-subnet-az-a` | Application / Internal ALB | `ap-southeast-2a` | `10.0.2.0/23` | 507 | `three-tier-private-app-rt` (`0.0.0.0/0` → NAT) |
| `three-tier-db-subnet-az-a` | DB Subnet Group | `ap-southeast-2a` | `10.0.4.0/23` | 507 | `three-tier-private-db-rt` (Local VPC only) |
| `three-tier-public-subnet-az-b` | Web / Public ALB | `ap-southeast-2b` | `10.0.6.0/23` | 507 | `three-tier-public-rt` (`0.0.0.0/0` → IGW) |
| `three-tier-app-subnet-az-b` | Application / Internal ALB | `ap-southeast-2b` | `10.0.8.0/23` | 507 | `three-tier-private-app-rt` (`0.0.0.0/0` → NAT) |
| `three-tier-db-subnet-az-b` | DB Subnet Group (Single-AZ RDS `database-1`) | `ap-southeast-2b` | `10.0.10.0/23` | 507 | `three-tier-private-db-rt` (Local VPC only) |

---

## Security Group Chaining

| Security Group Name | Attached Resource | Inbound Rule | Allowed Source |
| :--- | :--- | :--- | :--- |
| `three-tier-public-alb-sg` | `three-tier-public-alb` | HTTP `80`, HTTPS `443` | `0.0.0.0/0` |
| `three-tier-web-sg` | Web EC2 (`2a` & `2b`) | HTTP `80` | `three-tier-public-alb-sg` |
| `three-tier-internal-alb-sg` | `three-tier-internal-alb` | HTTP `80` | `three-tier-web-sg` |
| `three-tier-app-sg` | App EC2 (`2a` & `2b`) | Custom TCP `5000` | `three-tier-internal-alb-sg` |
| `three-tier-db-sg` | Amazon RDS (`database-1`) | MySQL `3306` | `three-tier-app-sg` |

---

## Repository Structure

```text
aws-3-tier-architecture-python-app/
├── README.md
├── architecture/
│   ├── aws-architecture.png
│   └── network-design.png
├── documentation/
│   ├── 01-networking.md
│   ├── 02-security-groups.md
│   ├── 03-web-tier.md
│   ├── 04-application-tier.md
│   ├── 05-database-tier.md
│   ├── 06-public-alb.md
│   ├── 07-internal-alb.md
│   ├── 08-nginx-proxy.md
│   ├── 09-database-integration.md
│   └── 10-validation.md
├── screenshots/
│   ├── vpc/
│   ├── ec2/
│   ├── rds/
│   ├── load-balancer/
│   └── application/
├── application/
│   ├── app.py
│   └── index.html
├── infrastructure/
│   └── nginx.conf
├── scripts/
└── extras/
    ├── App.md
    ├── DB.md
    └── proxy.md

```

---

## Step-by-Step Implementation Guides

Detailed configuration commands, verification checklists, and architecture notes for each phase are organized in the `documentation/` directory:

1. **[01. VPC & Core Networking Architecture](documentation/01-networking.md)** — VPC `10.0.0.0/20`, six `/23` subnets across `ap-southeast-2a` and `ap-southeast-2b`, IGW, NAT Gateway, and route tables.
2. **[02. Security Groups & Access Control](documentation/02-security-groups.md)** — Tier-to-tier Security Group chaining and bastion-less IAM/SSM administration.
3. **[03. Web Tier Deployment (EC2 & Nginx)](documentation/03-web-tier.md)** — Public Ubuntu EC2 provisioning and static frontend hosting.
4. **[04. Application Tier Deployment (Flask & Gunicorn)](documentation/04-application-tier.md)** — Private Ubuntu EC2 setup, Python virtual environment, and `systemd` Gunicorn service configuration.
5. **[05. Database Tier Deployment (Amazon RDS MySQL)](documentation/05-database-tier.md)** — DB Subnet Group, Single-AZ RDS `database-1` in `ap-southeast-2b`, schema creation, and least-privilege user setup.
6. **[06. Internet-Facing Public ALB](documentation/06-public-alb.md)** — Public ALB (`three-tier-public-alb`) and Web Target Group (`three-tier-web-tg`).
7. **[07. Internal Application Load Balancer](documentation/07-internal-alb.md)** — Private Internal ALB (`three-tier-internal-alb`) and App Target Group (`three-tier-app-tg`).
8. **[08. Nginx Reverse Proxy Configuration](documentation/08-nginx-proxy.md)** — Routing `/api/` requests from Nginx to the Internal ALB DNS.
9. **[09. Flask & RDS Database Integration](documentation/09-database-integration.md)** — Environment variable configuration and end-to-end SQL persistence verification.
10. **[10. End-to-End Validation, Failover & Auto Scaling](documentation/10-validation.md)** — Multi-AZ failover testing, EC2 Auto Scaling Groups, and safe resource cleanup order.

---

## Quick Deployment Summary

### 1. Database Initialization (`database-1` in `ap-southeast-2b`)
Connect from a private Application EC2 instance via MySQL client and initialize `feedbackdb`:
```sql
CREATE DATABASE IF NOT EXISTS feedbackdb;
USE feedbackdb;

CREATE TABLE IF NOT EXISTS feedback (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100),
  email VARCHAR(100),
  feedback TEXT,
  created TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
```

### 2. Application Tier (`three-tier-app-ec2-az-a` & `az-b`)
```bash
sudo apt update && sudo apt install python3-pip python3-venv python3-full default-mysql-client -y
python3 -m venv ~/venv && source ~/venv/bin/activate
pip install Flask PyMySQL gunicorn
# Configure /etc/systemd/system/flaskapp.service to run Gunicorn on 0.0.0.0:5000
sudo systemctl enable --now flaskapp
```

### 3. Web Tier (`three-tier-web-ec2-az-a` & `az-b`)
```bash
sudo apt update && sudo apt install nginx git -y
sudo cp index.html /usr/share/nginx/html/
# Update upstream in /etc/nginx/nginx.conf with three-tier-internal-alb DNS
sudo nginx -t && sudo systemctl restart nginx
```

---

## Resource Cleanup Order (`ap-southeast-2`)
To prevent ongoing AWS billing charges after testing, tear down resources in reverse dependency order:
1. Auto Scaling Groups (`three-tier-web-asg`, `three-tier-app-asg`) & Launch Templates
2. Load Balancers (`three-tier-public-alb`, `three-tier-internal-alb`) & Target Groups
3. EC2 Instances & Amazon RDS instance (`database-1` + `three-tier-db-subnet-group`)
4. NAT Gateway (`three-tier-nat-az-a`) & Elastic IP
5. Internet Gateway (`three-tier-igw`), Route Tables, Security Groups, Subnets, and VPC (`three-tier-ap-southeast-2-vpc`)