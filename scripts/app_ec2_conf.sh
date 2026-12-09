#!/bin/bash
set -e

apt-get update -y
apt-get install -y python3-pip python3-venv python3-full default-mysql-client git

mkdir -p /opt/app
rm -rf /tmp/Three-Tier-Architecture
git clone https://github.com/Vennilavanguvi/Three-Tier-Architecture.git /tmp/Three-Tier-Architecture

cp /tmp/Three-Tier-Architecture/app.py /opt/app/
if [ -f /tmp/Three-Tier-Architecture/App.md ]; then
  cp /tmp/Three-Tier-Architecture/App.md /opt/app/
fi

python3 -m venv /opt/app/venv
/opt/app/venv/bin/pip install --upgrade pip
/opt/app/venv/bin/pip install Flask PyMySQL gunicorn

chown -R ubuntu:ubuntu /opt/app