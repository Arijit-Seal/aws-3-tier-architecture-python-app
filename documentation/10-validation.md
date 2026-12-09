# 10. End-to-End Validation, Fault Tolerance & Auto Scaling

## Overview

This document summarizes the complete functional verification, Multi-AZ failover testing, optional EC2 Auto Scaling setup, and safe resource cleanup sequence for the AWS Three-Tier Architecture in **`ap-southeast-2`**.

## 1. End-to-End Validation Matrix

| Validation Area | Test Procedure | Expected Outcome | Status |
| :--- | :--- | :--- | :--- |
| **Public ALB Access** | Open `http://<PUBLIC-ALB-DNS>` in browser | Frontend feedback page loads with `HTTP 200 OK` | PASS |
| **Web Target Health** | Check `three-tier-web-tg` in EC2 Console | Both Web EC2 instances (`2a` & `2b`) report `Healthy` | PASS |
| **Internal ALB Routing** | Curl Internal ALB DNS from Web EC2 | Internal ALB routes HTTP `:80` to Flask `:5000` | PASS |
| **App Target Health** | Check `three-tier-app-tg` in EC2 Console | Both App EC2 instances (`2a` & `2b`) report `Healthy` | PASS |
| **Reverse Proxy** | Submit feedback form via Public UI | Nginx forwards `/api/submit` to Internal ALB without CORS errors | PASS |
| **Database Persistence** | Run `SELECT * FROM feedback;` on RDS `database-1` | Newly submitted feedback row appears with timestamp | PASS |
| **Security Group Isolation** | Attempt direct connection to App `:5000` or RDS `:3306` | Connection blocked/timed out from outside authorized SGs | PASS |

## 2. Multi-AZ Fault-Tolerance (Failover) Testing

| Failover Scenario | Action Taken | Observed Behavior | Status |
| :--- | :--- | :--- | :--- |
| **Web Tier Instance Failure** | Stopped `three-tier-web-ec2-az-a` (`ap-southeast-2a`) | `three-tier-public-alb` automatically routed 100% of user traffic to `three-tier-web-ec2-az-b` (`ap-southeast-2b`) with zero downtime. | PASS |
| **App Tier Instance Failure** | Stopped `three-tier-app-ec2-az-a` (`ap-southeast-2a`) | `three-tier-internal-alb` automatically routed API submissions to `three-tier-app-ec2-az-b` (`ap-southeast-2b`), persisting data to RDS `database-1`. | PASS |
| **Recovery Verification** | Restarted stopped EC2 instances | Both target groups automatically transitioned instances back to `Healthy`. | PASS |

## 3. Bonus: EC2 Auto Scaling Configuration

To enable automated horizontal scaling and self-healing across `ap-southeast-2a` and `ap-southeast-2b`:

| Component | Web Auto Scaling Group | Application Auto Scaling Group |
| :--- | :--- | :--- |
| **ASG Name** | `three-tier-web-asg` | `three-tier-app-asg` |
| **Launch Template** | `three-tier-web-lt` (Ubuntu + Nginx User Data + `three-tier-web-sg`) | `three-tier-app-lt` (Ubuntu + Python/Gunicorn systemd + `three-tier-app-sg`) |
| **Subnets** | `three-tier-public-subnet-az-a`, `three-tier-public-subnet-az-b` | `three-tier-app-subnet-az-a`, `three-tier-app-subnet-az-b` |
| **Target Group** | `three-tier-web-tg` | `three-tier-app-tg` |
| **Capacity (Min / Desired / Max)** | `2` / `2` / `4` | `2` / `2` / `4` |
| **Scaling Policy** | Target Tracking: Average CPU Utilization = `60%` | Target Tracking: Average CPU Utilization = `60%` |

## 4. Safe Resource Cleanup Order (`ap-southeast-2`)

To avoid ongoing AWS charges after demonstration, delete resources in reverse dependency order:

1. **Auto Scaling:** Delete `three-tier-web-asg`, `three-tier-app-asg`, and Launch Templates.
2. **Load Balancing:** Delete `three-tier-public-alb` and `three-tier-internal-alb`, then delete `three-tier-web-tg` and `three-tier-app-tg`.
3. **Compute & Database:** Terminate all EC2 instances and delete RDS instance `database-1` (and `three-tier-db-subnet-group`).
4. **NAT & Elastic IP:** Delete NAT Gateway `three-tier-nat-az-a` (wait for `Deleted` state), then release the Elastic IP.
5. **VPC & Networking:** Detach and delete `three-tier-igw`, delete custom Route Tables, Security Groups, Subnets, and finally `three-tier-ap-southeast-2-vpc`.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/application/` and link them below:*

* **End-to-End Live Application UI:** `../screenshots/application/live-app-ui.png`
* **Auto Scaling Groups & Scaling Policy:** `../screenshots/application/asg-config.png`