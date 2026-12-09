# 04. Application Tier Deployment (Private EC2, Flask & Gunicorn)

## Overview

The **Application (Backend) Tier** executes Python Flask business logic and communicates with Amazon RDS MySQL. Both instances reside in **private application subnets** (`ap-southeast-2a` and `ap-southeast-2b`) with no public IP addresses, receiving outbound internet access solely via `three-tier-nat-az-a`.

## 1. Application EC2 Instance Specifications

| Parameter | Application Instance A | Application Instance B |
| :--- | :--- | :--- |
| **Instance Name** | `three-tier-app-ec2-az-a` | `three-tier-app-ec2-az-b` |
| **Availability Zone** | `ap-southeast-2a` | `ap-southeast-2b` |
| **Subnet** | `three-tier-app-subnet-az-a` (`10.0.2.0/23`) | `three-tier-app-subnet-az-b` (`10.0.8.0/23`) |
| **AMI** | Ubuntu Server 22.04 / 24.04 LTS | Ubuntu Server 22.04 / 24.04 LTS |
| **Instance Type** | `t2.micro` / `t3.micro` | `t2.micro` / `t3.micro` |
| **Auto-Assign Public IP** | **Disabled** | **Disabled** |
| **Security Group** | `three-tier-app-sg` | `three-tier-app-sg` |
| **IAM Instance Profile** | SSM Managed Role (`AmazonSSMManagedInstanceCore`) | SSM Managed Role (`AmazonSSMManagedInstanceCore`) |

## 2. Python Virtual Environment & Dependencies

Connect to each private Application EC2 instance using **SSM Session Manager** and install Python, MySQL client libraries, Flask, PyMySQL, and Gunicorn:

```bash
# 1. Install Python 3 virtual environment tools and MySQL client
sudo apt update && sudo apt install python3-pip python3-venv python3-full default-mysql-client -y

# 2. Create and activate Python virtual environment
python3 -m venv ~/venv
source ~/venv/bin/activate

# 3. Install required Python packages
pip install Flask PyMySQL gunicorn

# 4. Clone source repository and copy application files
git clone https://github.com/Vennilavanguvi/Three-Tier-Architecture.git
mkdir -p ~/app
cp Three-Tier-Architecture/app.py ~/app/
```

## 3. Production Process Management (`systemd` + Gunicorn)

To ensure the Flask application starts automatically on boot and binds to `0.0.0.0:5000` for Internal ALB health checks, configure a `systemd` service unit (`/etc/systemd/system/flaskapp.service`):

```ini
[Unit]
Description=Gunicorn instance to serve Flask Three-Tier Application
After=network.target

[Service]
User=ubuntu
Group=www-data
WorkingDirectory=/home/ubuntu/app
Environment="PATH=/home/ubuntu/venv/bin"
Environment="DB_HOST=<YOUR_RDS_ENDPOINT>"
Environment="DB_USER=<APP_DB_USER>"
Environment="DB_PASSWORD=<APP_DB_PASSWORD>"
Environment="DB_NAME=feedbackdb"
ExecStart=/home/ubuntu/venv/bin/gunicorn --workers 3 --bind 0.0.0.0:5000 app:app
Restart=always

[Install]
WantedBy=multi-user.target
```

Enable and start the service on both Application EC2 instances:

```bash
sudo systemctl daemon-reload
sudo systemctl enable flaskapp
sudo systemctl start flaskapp
sudo systemctl status flaskapp

# Verify local endpoint on port 5000
curl http://localhost:5000/
```

## 4. Verification Checklist

* [x] Both Application EC2 instances deployed in private subnets with **Public IP disabled**.
* [x] Virtual environment `~/venv` configured with `Flask`, `PyMySQL`, and `gunicorn`.
* [x] `flaskapp.service` running under `systemd` and listening on `0.0.0.0:5000`.
* [x] Application survives instance reboot automatically.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/ec2/` and link them below:*

* **Private App EC2 Instances (No Public IP):** `../screenshots/ec2/app-instances.png`
* **Systemd Gunicorn Service Active Status:** `../screenshots/ec2/flask-systemd.png`