# 09. Flask Backend & Amazon RDS Integration

## Overview

This phase connects the **Application Tier** (`app.py` running via Gunicorn on `three-tier-app-ec2-az-a` and `three-tier-app-ec2-az-b`) to the **Database Tier** (Amazon RDS MySQL `database-1` in `ap-southeast-2b`). Database credentials are injected via environment variables in the `systemd` service unit rather than hardcoded inside source control.

## 1. Connection Parameters

| Environment Variable | Value / Description |
| :--- | :--- |
| `DB_HOST` | `database-1.cdco2o8ykw8o.ap-southeast-2.rds.amazonaws.com` (RDS Endpoint) |
| `DB_PORT` | `3306` |
| `DB_USER` | `flask_user` (Least-privilege application user) |
| `DB_PASSWORD` | Stored securely in `/etc/systemd/system/flaskapp.service` (or AWS Secrets Manager) |
| `DB_NAME` | `feedbackdb` |

## 2. Applying Configuration & Restarting Gunicorn

On **both** `three-tier-app-ec2-az-a` and `three-tier-app-ec2-az-b`:

```bash
# 1. Reload systemd daemon after updating DB environment variables
sudo systemctl daemon-reload

# 2. Restart the Flask/Gunicorn service
sudo systemctl restart flaskapp

# 3. Verify service logs show clean startup with zero DB connection errors
sudo journalctl -u flaskapp -n 25 --no-pager
```

## 3. End-to-End Integration Verification

1. Open the public application URL in a browser: `http://<PUBLIC-ALB-DNS>/`.
2. Fill out the **Name**, **Email**, and **Feedback** fields and submit the form.
3. Connect to RDS from a private Application EC2 instance and query the `feedback` table:

```bash
mysql -h database-1.cdco2o8ykw8o.ap-southeast-2.rds.amazonaws.com -P 3306 -u flask_user -p
```

```sql
USE feedbackdb;
SELECT id, name, email, feedback, created FROM feedback ORDER BY id DESC;
```

## 4. Verification Checklist

* [x] Credentials stored via environment variables (never committed to GitHub).
* [x] Both `three-tier-app-ec2-az-a` and `three-tier-app-ec2-az-b` restarted and healthy in `three-tier-app-tg`.
* [x] Test submission via Public ALB UI persists into `feedbackdb.feedback` on RDS `database-1`.

## 5. Evidence Screenshots

*Place captured screenshots inside `screenshots/application/` and `screenshots/rds/` and link them below:*

* **Web Browser Feedback Form Submission:** `../screenshots/application/feedback-submitted.png`
* **MySQL `SELECT * FROM feedback;` Query Output:** `../screenshots/rds/sql-verification.png`