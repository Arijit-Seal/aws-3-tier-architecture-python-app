# 05. Database Tier Deployment (Amazon RDS MySQL)

## Overview

The **Persistence (Data) Tier** uses **Amazon RDS for MySQL** deployed inside isolated private database subnets (`10.0.4.0/23` and `10.0.10.0/23`) with zero internet routing. For cost-efficient operation, the database is deployed as a **Single-AZ instance (`database-1`)** hosted in **`ap-southeast-2b`**, backed by a Multi-AZ DB Subnet Group.

## 1. DB Subnet Group Configuration

| Parameter | Value |
| :--- | :--- |
| **DB Subnet Group Name** | `three-tier-db-subnet-group` |
| **VPC** | `three-tier-ap-southeast-2-vpc` (`10.0.0.0/20`) |
| **Availability Zones** | `ap-southeast-2a`, `ap-southeast-2b` |
| **Included Subnets** | `three-tier-db-subnet-az-a` (`10.0.4.0/23`)<br>`three-tier-db-subnet-az-b` (`10.0.10.0/23`) |

## 2. RDS Instance Specifications

| Parameter | Value |
| :--- | :--- |
| **DB Instance Identifier** | `database-1` |
| **Engine** | MySQL Community |
| **Deployment Option** | **Single-AZ DB instance** |
| **Hosted Availability Zone** | `ap-southeast-2b` (`three-tier-db-subnet-az-b`) |
| **Public Access** | **No** (Private VPC access only) |
| **VPC Security Group** | `three-tier-db-sg` (Inbound `TCP 3306` from `three-tier-app-sg`) |
| **Initial Database Name** | `feedbackdb` |

## 3. Schema Initialization & Least-Privilege User

Connect to RDS from one of the private Application EC2 instances (`three-tier-app-ec2-az-a` or `az-b`) using the MySQL CLI:

```bash
mysql -h <YOUR_RDS_ENDPOINT>.ap-southeast-2.rds.amazonaws.com -P 3306 -u admin -p
```

Execute the SQL statements to create `feedbackdb`, the `feedback` table, and a dedicated least-privilege application user:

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

-- Create dedicated least-privilege user for the Flask application
CREATE USER 'flask_user'@'10.0.%' IDENTIFIED BY '<STRONG_APP_PASSWORD>';
GRANT SELECT, INSERT, UPDATE, DELETE ON feedbackdb.* TO 'flask_user'@'10.0.%';
FLUSH PRIVILEGES;

SHOW TABLES;
DESCRIBE feedback;
```

## 4. Verification Checklist

* [x] `three-tier-db-subnet-group` spans `ap-southeast-2a` and `ap-southeast-2b`.
* [x] RDS instance `database-1` status is `Available` in `ap-southeast-2b` (Single-AZ).
* [x] **Publicly accessible** is set to `No`.
* [x] Private App EC2 connects to RDS on port `3306` and verifies `feedback` table schema.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/rds/` and link them below:*

* **RDS Summary & Single-AZ (`ap-southeast-2b`) Status:** `../screenshots/rds/rds-summary.png`
* **DB Subnet Group Configuration:** `../screenshots/rds/db-subnet-group.png`
* **MySQL CLI Table Creation Output:** `../screenshots/rds/mysql-schema.png`