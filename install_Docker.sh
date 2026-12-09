#!/bin/bash

# =========================================================
# Docker & Docker Compose Auto-Install Script for Debian 13
# =========================================================

set -e

if [ "$EUID" -ne 0 ]; then
  echo "ERROR: This script must be run as root."
  echo "Usage: sudo ./install_docker.sh"
  exit 1
fi

echo "=== [1/4] Installing Docker's Official GPG Key ==="
apt update
apt install -y ca-certificates curl
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg -o /etc/apt/keyrings/docker.asc
chmod a+r /etc/apt/keyrings/docker.asc

echo "=== [2/4] Installing Repository ==="
tee /etc/apt/sources.list.d/docker.sources <<EOF
Types: deb
URIs: https://download.docker.com/linux/debian
Suites: $(. /etc/os-release && echo "$VERSION_CODENAME")
Components: stable
Architectures: $(dpkg --print-architecture)
Signed-By: /etc/apt/keyrings/docker.asc
EOF

echo "=== [3/4] Installing Docker & Docker Compose ==="
apt update
apt install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
systemctl enable --now docker
systemctl status docker --no-pager

echo "=== [4/4] Checking Docker & Docker Compose ==="
docker compose version
docker run --rm hello-world