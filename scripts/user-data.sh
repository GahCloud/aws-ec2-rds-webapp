#!/bin/bash
set -euo pipefail

# Bootstrap script for the demo web tier (Amazon Linux 2023)
# Injected via EC2 launch template user_data.

exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1

echo "==> Updating packages"
dnf -y update

echo "==> Installing nginx and postgresql client tools"
dnf -y install nginx postgresql15

echo "==> Writing demo index page"
cat >/usr/share/nginx/html/index.html <<'HTML'
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="utf-8" />
  <title>Demo 3-Tier Web App</title>
  <style>
    body { font-family: system-ui, sans-serif; max-width: 720px; margin: 3rem auto; padding: 0 1rem; }
    code { background: #f4f4f4; padding: 0.15rem 0.35rem; border-radius: 4px; }
  </style>
</head>
<body>
  <h1>aws-ec2-rds-webapp</h1>
  <p>Instance booted via Auto Scaling Group + user-data.</p>
  <ul>
    <li>ALB health checks hit this page on port 80</li>
    <li>RDS endpoint available via environment / SSM in real apps</li>
    <li>Static assets should be served from the companion S3 bucket</li>
  </ul>
</body>
</html>
HTML

systemctl enable nginx
systemctl start nginx

echo "==> Writing health endpoint"
echo "ok" >/usr/share/nginx/html/health

# Placeholder: application would read DB_* and ASSETS_BUCKET from instance tags / SSM
echo "DB_HOST=${db_host}" >/etc/webapp.env
echo "ASSETS_BUCKET=${assets_bucket}" >>/etc/webapp.env

echo "==> Bootstrap complete"
