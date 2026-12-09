# 06. Internet-Facing Public Application Load Balancer

## Overview

The **Public Application Load Balancer (`three-tier-public-alb`)** serves as the single internet-facing entry point into the architecture. It distributes incoming HTTP requests evenly across healthy Nginx web servers in **`ap-southeast-2a`** and **`ap-southeast-2b`**.

## 1. Web Target Group Configuration

| Parameter | Value |
| :--- | :--- |
| **Target Group Name** | `three-tier-web-tg` |
| **Target Type** | Instances |
| **Protocol / Port** | `HTTP` : `80` |
| **VPC** | `three-tier-ap-southeast-2-vpc` |
| **Health Check Protocol / Path** | `HTTP` — `/` |
| **Healthy Threshold** | `2` consecutive successes |
| **Registered Targets** | `three-tier-web-ec2-az-a` (`ap-southeast-2a`), `three-tier-web-ec2-az-b` (`ap-southeast-2b`) |

## 2. Public ALB Configuration

| Parameter | Value |
| :--- | :--- |
| **Load Balancer Name** | `three-tier-public-alb` |
| **Scheme** | **Internet-facing** |
| **IP Address Type** | IPv4 |
| **VPC** | `three-tier-ap-southeast-2-vpc` |
| **Subnets / AZs** | `three-tier-public-subnet-az-a` (`ap-southeast-2a`)<br>`three-tier-public-subnet-az-b` (`ap-southeast-2b`) |
| **Security Group** | `three-tier-public-alb-sg` (Inbound `TCP 80` from `0.0.0.0/0`) |
| **Listener Rule** | `HTTP : 80` → Forward to `three-tier-web-tg` |

## 3. Verification Steps

1. Navigate to **EC2 → Target Groups → `three-tier-web-tg`** and confirm both Web EC2 instances show **`Healthy`**.
2. Copy the DNS name of `three-tier-public-alb` (e.g., `three-tier-public-alb-xxxxxxxx.ap-southeast-2.elb.amazonaws.com`).
3. Open `http://<PUBLIC-ALB-DNS>` in a web browser and confirm the HTML feedback form loads properly.

## 4. Verification Checklist

* [x] `three-tier-web-tg` reports `2 Healthy` targets across `ap-southeast-2a` and `ap-southeast-2b`.
* [x] `three-tier-public-alb` state is `Active` and Internet-facing.
* [x] Browser renders the frontend page via the Public ALB DNS endpoint.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/load-balancer/` and link them below:*

* **Public ALB Details & Listeners:** `../screenshots/load-balancer/public-alb.png`
* **Web Target Group Healthy Status:** `../screenshots/load-balancer/web-tg-health.png`