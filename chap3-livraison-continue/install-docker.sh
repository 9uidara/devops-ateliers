#!/usr/bin/env bash
# Atelier Chap 3 - Partie I (questions 1 à 3) : installation de Docker Engine sur Ubuntu
# Doc officielle : https://docs.docker.com/engine/install/ubuntu/#install-using-the-repository
# Usage : bash install-docker.sh
set -euo pipefail

echo "===== Q1 : installation de Docker (dépôt officiel) ====="
# Supprimer d'éventuels paquets non officiels
for pkg in docker.io docker-doc docker-compose docker-compose-v2 podman-docker containerd runc; do
  sudo apt-get remove -y "$pkg" >/dev/null 2>&1 || true
done

sudo apt-get update
sudo apt-get install -y ca-certificates curl
sudo install -m 0755 -d /etc/apt/keyrings
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
sudo chmod a+r /etc/apt/keyrings/docker.asc

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu \
  $(. /etc/os-release && echo "${UBUNTU_CODENAME:-$VERSION_CODENAME}") stable" | \
  sudo tee /etc/apt/sources.list.d/docker.list > /dev/null

sudo apt-get update
# docker-buildx-plugin : évite l'avertissement "legacy builder is deprecated" de docker build
sudo apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "===== Q2 : état du service docker ====="
sudo systemctl enable --now docker
sudo systemctl status docker --no-pager | head -n 5

echo "===== Q3 : correction de l'erreur 'permission denied' de 'docker ps' ====="
sudo usermod -a -G docker "$USER"
echo
echo ">>> Q4 : déconnectez-vous puis reconnectez-vous (sous WSL : 'wsl --shutdown' dans PowerShell),"
echo ">>> puis relancez 'docker ps' : il doit afficher l'en-tête CONTAINER ID ... sans erreur."
