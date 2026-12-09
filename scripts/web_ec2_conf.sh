#!/bin/bash
set -e
apt-get update -y
apt-get install -y nginx git
systemctl enable nginx
rm -rf /tmp/Three-Tier-Architecture
git clone https://github.com/Vennilavanguvi/Three-Tier-Architecture.git /tmp/Three-Tier-Architecture
cp /tmp/Three-Tier-Architecture/index.html /usr/share/nginx/html/
systemctl restart nginx