# 07. Internal Application Load Balancer

## Overview

The **Internal Application Load Balancer (`three-tier-internal-alb`)** decouples the Web Tier from the Application Tier. Deployed exclusively inside the private application subnets across **`ap-southeast-2a`** and **`ap-southeast-2b`**, it receives proxied API requests from Nginx on port `80` and load-balances them across private Flask/Gunicorn instances on port `5000`.

## 1. Application Target Group Configuration

| Parameter | Value |
| :--- | :--- |
| **Target Group Name** | `three-tier-app-tg` |
| **Target Type** | Instances |
| **Protocol / Port** | `HTTP` : `5000` |
| **VPC** | `three-tier-ap-southeast-2-vpc` |
| **Health Check Protocol / Path** | `HTTP` — `/` |
| **Healthy Threshold** | `2` consecutive successes |
| **Registered Targets** | `three-tier-app-ec2-az-a` (`ap-southeast-2a`), `three-tier-app-ec2-az-b` (`ap-southeast-2b`) |

## 2. Internal ALB Configuration

| Parameter | Value |
| :--- | :--- |
| **Load Balancer Name** | `three-tier-internal-alb` |
| **Scheme** | **Internal** |
| **IP Address Type** | IPv4 |
| **VPC** | `three-tier-ap-southeast-2-vpc` |
| **Subnets / AZs** | `three-tier-app-subnet-az-a` (`ap-southeast-2a`)<br>`three-tier-app-subnet-az-b` (`ap-southeast-2b`) |
| **Security Group** | `three-tier-internal-alb-sg` (Inbound `TCP 80` from `three-tier-web-sg`) |
| **Listener Rule** | `HTTP : 80` → Forward to `three-tier-app-tg` (Port `5000`) |

## 3. Tier-to-Tier Connectivity Test

From a **Web EC2 instance** (`three-tier-web-ec2-az-a`), verify that the Internal ALB routes requests to the private Flask tier:

```bash
curl -i http://internal-three-tier-internal-alb-xxxxxxxx.ap-southeast-2.elb.amazonaws.com/
```

## 4. Verification Checklist

* [x] `three-tier-app-tg` reports `2 Healthy` targets on port `5000` across `ap-southeast-2a` and `ap-southeast-2b`.
* [x] `three-tier-internal-alb` scheme is `Internal` (no public IPv4 address).
* [x] `curl` from Web EC2 to Internal ALB DNS succeeds with `HTTP 200 OK`.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/load-balancer/` and link them below:*

* **Internal ALB Details & Listeners:** `../screenshots/load-balancer/internal-alb.png`
* **Application Target Group Healthy Status:** `../screenshots/load-balancer/app-tg-health.png`