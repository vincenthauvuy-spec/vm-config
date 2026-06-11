#!/bin/bash
# ─────────────────────────────────────────────────
# Installation de Docker sur Debian (trixie/bookworm)
# À exécuter en root ou avec sudo, UNE SEULE FOIS
# ─────────────────────────────────────────────────

set -e

echo "==> Mise à jour des paquets..."
apt-get update -q

echo "==> Installation des dépendances..."
apt-get install -y ca-certificates curl gnupg

echo "==> Ajout du dépôt officiel Docker..."
install -m 0755 -d /etc/apt/keyrings
curl -fsSL https://download.docker.com/linux/debian/gpg \
    | gpg --dearmor -o /etc/apt/keyrings/docker.gpg
chmod a+r /etc/apt/keyrings/docker.gpg

echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" \
  | tee /etc/apt/sources.list.d/docker.list > /dev/null

echo "==> Installation de Docker Engine..."
apt-get update -q
apt-get install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin

echo "==> Activation du service Docker..."
systemctl enable docker
systemctl start docker

# Ajouter l'utilisateur courant au groupe docker (évite sudo)
if [ -n "$SUDO_USER" ]; then
    usermod -aG docker "$SUDO_USER"
    echo "==> Utilisateur $SUDO_USER ajouté au groupe docker"
    echo "    ⚠  Déconnecte-toi/reconnecte-toi pour que ça prenne effet"
fi

echo ""
echo "✓ Docker installé avec succès !"
docker --version
docker compose version
