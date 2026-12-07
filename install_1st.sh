#!/bin/bash

# =================================================
# Initial Tools Auto-Install Script for Debian 13 
# =================================================

set -e

if [ "$EUID" -ne 0 ]; then
  echo "ERROR: This script must be run as root."
  echo "Usage: sudo ./install_1st.sh"
  exit 1
fi

echo "=== [1/5] Updating Package Lists ==="
apt update

echo "=== [2/5] Installing curl ==="
if ! command -v curl >/dev/null 2>&1; then
    echo "curl is not installed. Installing now..."
    apt install -y curl
else
    echo "curl is already installed"
fi

echo "=== [3/5] Installing Cockpit ==="
apt install -y cockpit
systemctl enable --now cockpit.socket

echo "=== [4/5] Installing Webmin ==="
curl -fsL -o webmin-setup-repo.sh https://raw.githubusercontent.com/webmin/webmin/master/webmin-setup-repo.sh
sh webmin-setup-repo.sh -f
rm -f webmin-setup-repo.sh
apt install webmin --install-recommends -y
systemctl enable --now webmin

echo "=== [5/5] Installing File Ctrl Tools ==="
apt install -y fdclone mc

IP_ADDR=$(hostname -I | awk '{print $1}')

echo "========================================================="
echo " SUCCESS! Installation completed."
echo " Webmin and Cockpit are installed."
echo " Please test for accessing the site."
echo "---------------------------------------------------------"
echo " Webmin Access URL  : https://${IP_ADDR}:10000"
echo " Cockpit Access URL : https://${IP_ADDR}:9090"
echo "========================================================="