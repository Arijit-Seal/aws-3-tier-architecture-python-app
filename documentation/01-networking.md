# 01. VPC & Core Networking Architecture

## Overview
The foundation of the three-tier architecture is a custom Virtual Private Cloud (VPC) provisioned in the **Asia Pacific (Sydney) — `ap-southeast-2`** region. The network is segmented across two Availability Zones (**`ap-southeast-2a`** and **`ap-southeast-2b`**) into three distinct logical tiers: **Public (Web)**, **Private Application**, and **Private Database**.

---

## 1. VPC Configuration

| Parameter | Value | Description |
| :--- | :--- | :--- |
| **VPC Name** | `three-tier-ap-southeast-2-vpc` | Custom isolated virtual network |
| **Region** | `ap-southeast-2` (Sydney) | Primary AWS deployment region |
| **IPv4 CIDR Block** | `10.0.0.0/20` | Provides 4,096 total IPv4 addresses |
| **Tenancy** | Default | Shared hardware tenancy |
| **DNS Resolution** | Enabled | Enables Amazon-provided DNS server resolution |
| **DNS Hostnames** | Enabled | Assigns public/private DNS hostnames to EC2 instances |

---

## 2. Subnet CIDR Allocation Plan

The `10.0.0.0/20` CIDR block is divided into six `/23` subnets (three per Availability Zone). Each `/23` subnet contains **512 total IPv4 addresses**, with **507 usable IP addresses** after accounting for the 5 IP addresses reserved by AWS in every subnet.

| Subnet Name | Tier | Availability Zone | IPv4 CIDR | Usable IPs | Auto-Assign Public IP |
| :--- | :--- | :--- | :--- | :--- | :--- |
| `three-tier-public-subnet-az-a` | Public (Web / ALB) | `ap-southeast-2a` | `10.0.0.0/23` | 507 | Enabled |
| `three-tier-app-subnet-az-a` | Private (App / Internal ALB) | `ap-southeast-2a` | `10.0.2.0/23` | 507 | Disabled |
| `three-tier-db-subnet-az-a` | Private (Database) | `ap-southeast-2a` | `10.0.4.0/23` | 507 | Disabled |
| `three-tier-public-subnet-az-b` | Public (Web / ALB) | `ap-southeast-2b` | `10.0.6.0/23` | 507 | Enabled |
| `three-tier-app-subnet-az-b` | Private (App / Internal ALB) | `ap-southeast-2b` | `10.0.8.0/23` | 507 | Disabled |
| `three-tier-db-subnet-az-b` | Private (Database) | `ap-southeast-2b` | `10.0.10.0/23` | 507 | Disabled |

---

## 3. Gateways & Address Translation

| Resource Type | Resource Name | Placement / Attachment | Purpose |
| :--- | :--- | :--- | :--- |
| **Internet Gateway (IGW)** | `three-tier-igw` | Attached to `three-tier-ap-southeast-2-vpc` | Enables bidirectional internet traffic for the Internet-facing ALB and outbound NAT traffic. |
| **Elastic IP (EIP)** | `three-tier-nat-eip` | Allocated in `ap-southeast-2` | Provides a static public IPv4 address for the NAT Gateway. |
| **NAT Gateway** | `three-tier-nat-az-a` | Deployed in `three-tier-public-subnet-az-a` | Allows private application instances to initiate outbound internet connections (e.g., `apt` updates, `pip` packages, SSM endpoints) while blocking unsolicited inbound internet traffic. |

---

## 4. Route Tables & Subnet Associations

Three dedicated route tables enforce traffic isolation between tiers:

### 4.1 Public Route Table (`three-tier-public-rt`)
* **Associated Subnets:** `three-tier-public-subnet-az-a`, `three-tier-public-subnet-az-b`

| Destination | Target | Status | Purpose |
| :--- | :--- | :--- | :--- |
| `10.0.0.0/20` | `local` | Active | Internal VPC communication |
| `0.0.0.0/0` | `three-tier-igw` | Active | Routes internet-bound traffic via the Internet Gateway |

### 4.2 Private Application Route Table (`three-tier-private-app-rt`)
* **Associated Subnets:** `three-tier-app-subnet-az-a`, `three-tier-app-subnet-az-b`

| Destination | Target | Status | Purpose |
| :--- | :--- | :--- | :--- |
| `10.0.0.0/20` | `local` | Active | Internal VPC communication |
| `0.0.0.0/0` | `three-tier-nat-az-a` | Active | Routes outbound internet traffic through the NAT Gateway |

### 4.3 Private Database Route Table (`three-tier-private-db-rt`)
* **Associated Subnets:** `three-tier-db-subnet-az-a`, `three-tier-db-subnet-az-b`

| Destination | Target | Status | Purpose |
| :--- | :--- | :--- | :--- |
| `10.0.0.0/20` | `local` | Active | Strictly isolated to internal VPC traffic only (no internet route) |

---

## 5. Verification Checklist

- [x] VPC `three-tier-ap-southeast-2-vpc` created with CIDR `10.0.0.0/20`.
- [x] **DNS resolution** and **DNS hostnames** verified as `Enabled`.
- [x] All 6 subnets created across `ap-southeast-2a` and `ap-southeast-2b` without CIDR overlap.
- [x] Internet Gateway `three-tier-igw` status is `Attached`.
- [x] NAT Gateway `three-tier-nat-az-a` status is `Available` in `three-tier-public-subnet-az-a`.
- [x] All 3 route tables properly associated with their respective tier subnets.

---

## 6. Evidence Screenshots
*Place captured AWS Console screenshots inside `screenshots/vpc/` and link them below:*
* **VPC & Subnets Overview:** `../screenshots/vpc/vpc-subnets.png`
* **Route Tables & Associations:** `../screenshots/vpc/route-tables.png`
* **Internet & NAT Gateways:** `../screenshots/vpc/gateways.png`