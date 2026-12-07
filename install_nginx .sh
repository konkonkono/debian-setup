#!/bin/bash

# =================================================
# Install nginx port80 Script for Debian 13 
# =================================================

set -e

if [ "$EUID" -ne 0 ]; then
  echo "ERROR: This script must be run as root."
  echo "Usage: sudo ./install_1st.sh"
  exit 1
fi

echo "=== [1/2] Change Apache2 Port 80 -> 8080 ==="

#Back up
cp /etc/apache2/ports.conf /etc/apache2/ports.conf.bak
cp /etc/apache2/sites-available/000-default.conf /etc/apache2/sites-available/000-default.conf.bak

#Change
sed -i 's/^Listen 80$/Listen 8080/' /etc/apache2/ports.conf
sed -i 's/<VirtualHost \*:80>/<VirtualHost *:8080>/g' /etc/apache2/sites-available/000-default.conf

# Apache2 Check and Reboot
echo "Apache2 Check and Reboot..."
apache2ctl configtest
systemctl restart apache2

echo "=== [1/2] Install Nginx Port 80 ==="

apt-get update
apt-get install -y nginx

# Reboot Nginx
systemctl enable nginx
systemctl restart nginx

echo "=== Port Checking ==="
ss -tlnp | grep -E ':(80|8080)\s' || true