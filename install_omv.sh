#!/bin/bash

# =================================================
# OpenMediaVault Auto-Install Script for Debian 13 
# =================================================

# Exit immediately if a command exits with a non-zero status
set -e

# Check if the script is run as root
if [ "$EUID" -ne 0 ]; then
  echo "ERROR: This script must be run as root."
  echo "Usage: sudo ./install_omv.sh"
  exit 1
fi

echo "=== Installing OMV ==="
apt update
wget -O - https://github.com/OpenMediaVault-Plugin-Developers/installScript/raw/master/install | sudo bash

IP_ADDR=$(hostname -I | awk '{print $1}')

echo "========================================================="
echo " SUCCESS! Installation completed."
echo " OMV now running and deploying."
echo " Please wait for 2-3 minutes before accessing the site."
echo "---------------------------------------------------------"
echo " Access URL : https://${IP_ADDR}"
echo " Default ID : admin"
echo " Default PW : openmediavault"
echo "========================================================="

