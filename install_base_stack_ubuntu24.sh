#!/usr/bin/env bash
set -euo pipefail

echo "==> Detect OS"
source /etc/os-release
if [[ "${ID}" != "ubuntu" || "${VERSION_ID}" != "24.04" ]]; then
  echo "Script ini ditujukan untuk Ubuntu 24.04 LTS."
  echo "Detected: ${PRETTY_NAME}"
  exit 1
fi

echo "==> Remove old/conflicting packages (if any)"
sudo apt-get update
sudo apt-get remove -y docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc || true

echo "==> Install base packages"
sudo apt-get install -y \
  ca-certificates \
  curl \
  gnupg \
  net-tools \
  nginx \
  snapd

echo "==> Setup Docker official repository"
sudo install -m 0755 -d /etc/apt/keyrings

if [ ! -f /etc/apt/keyrings/docker.asc ]; then
  curl -fsSL https://download.docker.com/linux/ubuntu/gpg | sudo gpg --dearmor -o /etc/apt/keyrings/docker.gpg
  sudo chmod a+r /etc/apt/keyrings/docker.gpg
fi

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] https://download.docker.com/linux/ubuntu \
  ${VERSION_CODENAME} stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "==> Install Docker Engine + Compose plugin"
sudo apt-get update
sudo apt-get install -y \
  docker-ce \
  docker-ce-cli \
  containerd.io \
  docker-buildx-plugin \
  docker-compose-plugin

echo "==> Enable services"
sudo systemctl enable --now docker
sudo systemctl enable --now nginx
sudo systemctl enable --now snapd.socket

echo "==> Add current user to docker group"
sudo usermod -aG docker "$USER" || true

echo "==> Install Certbot via snap"
sudo snap install core
sudo snap refresh core

sudo apt-get remove -y certbot || true
sudo snap install --classic certbot
sudo ln -sf /snap/bin/certbot /usr/bin/certbot

echo "==> Install certbot nginx plugin"
sudo snap set certbot trust-plugin-with-root=ok || true
sudo snap install certbot-nginx || true

echo "==> Versions"
echo "--- Docker ---"
docker --version || true
echo "--- Docker Compose ---"
docker compose version || true
echo "--- Nginx ---"
nginx -v || true
echo "--- Certbot ---"
certbot --version || true
echo "--- net-tools ---"
command -v ifconfig || true

echo
echo "==> DONE"
echo "Notes:"
echo "1. Logout/login lagi atau jalankan: newgrp docker"
echo "2. Test docker:"
echo "   docker run hello-world"
echo "3. Untuk issue SSL domain dengan nginx:"
echo "   sudo certbot --nginx -d domainkamu.com -d www.domainkamu.com"
