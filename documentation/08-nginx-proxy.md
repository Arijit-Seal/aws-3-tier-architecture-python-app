# 08. Nginx Reverse Proxy Configuration

## Overview

To allow browser clients to submit feedback without exposing the private Application Tier or triggering Cross-Origin Resource Sharing (CORS) issues, **Nginx** on both Web EC2 instances (`three-tier-web-ec2-az-a` and `three-tier-web-ec2-az-b`) is configured as a **reverse proxy**. Static assets are served locally from `/usr/share/nginx/html/`, while API requests (`/api/`) are forwarded upstream to `three-tier-internal-alb`.

## 1. Proxy Routing Flow

```text
Browser ──► Public ALB (:80) ──► Web EC2 Nginx (:80)
                                    ├── GET  /           ──► /usr/share/nginx/html/index.html
                                    └── POST /api/submit ──► Internal ALB (:80) ──► Flask App (:5000)
```

## 2. Nginx Configuration Steps

Perform the following steps on **both** `three-tier-web-ec2-az-a` and `three-tier-web-ec2-az-b`:

```bash
# 1. Back up the default Nginx configuration
sudo cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak

# 2. Copy the repository's nginx.conf (or update site server block)
sudo cp ~/Three-Tier-Architecture/nginx.conf /etc/nginx/nginx.conf

# 3. Replace placeholder upstream address with your actual Internal ALB DNS name
sudo sed -i 's|YOUR-INTERNAL-ALB-DNS|internal-three-tier-internal-alb-xxxxxxxx.ap-southeast-2.elb.amazonaws.com|g' /etc/nginx/nginx.conf
```

### Example Reverse Proxy `location` Block

```nginx
server {
    listen 80;
    server_name _;

    root /usr/share/nginx/html;
    index index.html;

    location / {
        try_files $uri $uri/ =404;
    }

    location /api/ {
        proxy_pass http://internal-three-tier-internal-alb-xxxxxxxx.ap-southeast-2.elb.amazonaws.com/;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
    }
}
```

## 3. Syntax Validation & Reload

```bash
# Validate Nginx configuration syntax
sudo nginx -t

# Restart Nginx to apply reverse proxy changes
sudo systemctl restart nginx
sudo systemctl status nginx
```

## 4. Verification Checklist

* [x] Existing `/etc/nginx/nginx.conf` backed up prior to modification.
* [x] Internal ALB DNS configured accurately on **both** Web EC2 instances (`2a` and `2b`).
* [x] `sudo nginx -t` reports `syntax is ok` and `test is successful`.
* [x] API requests sent to `http://<PUBLIC-ALB-DNS>/api/submit` forward cleanly to Flask.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/ec2/` and link them below:*

* **Nginx Configuration Test (`nginx -t`):** `../screenshots/ec2/nginx-proxy-test.png`