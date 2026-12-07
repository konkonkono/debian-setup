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

echo "=== [1/3] Updating Package Lists ==="
apt update

echo "=== [2/3] Add Repository contrib non-free non-free-firmware ==="
apt install -y software-properties-common
apt-add-repository -y contrib non-free non-free-firmware
apt update

echo "=== [3/3] Installing Nvidia Graphic Driver ==="
apt install -y linux-headers-$(uname -r) nvidia-driver firmware-misc-nonfree

echo "========================================================="
echo " SUCCESS! Installation completed."
echo " Nvidia Graphic Driver installed."
echo " Reboot."
echo "========================================================="

read -n 1 -s -r -p "Press any key to reboot..."
echo ""

reboot
