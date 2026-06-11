#!/bin/bash
# ─────────────────────────────────────────────────
# LOCMNS - Script de déploiement
# Usage : ./deploy.sh
# ─────────────────────────────────────────────────

set -e  # Arrêt immédiat si une commande échoue

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo -e "${GREEN}   LOCMNS - Déploiement                ${NC}"
echo -e "${GREEN}═══════════════════════════════════════${NC}"

# ── 1. Vérifications préalables ──────────────────
echo -e "\n${YELLOW}[1/5] Vérification des prérequis...${NC}"

if ! command -v docker &> /dev/null; then
    echo -e "${RED}✗ Docker non installé. Lance install-docker.sh d'abord.${NC}"
    exit 1
fi

if ! docker compose version &> /dev/null; then
    echo -e "${RED}✗ Docker Compose plugin non trouvé.${NC}"
    exit 1
fi

if [ ! -f ".env" ]; then
    echo -e "${RED}✗ Fichier .env manquant. Copie .env.example et remplis-le.${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Prérequis OK${NC}"

# ── 2. Copie des sources ─────────────────────────
echo -e "\n${YELLOW}[2/5] Vérification de la structure...${NC}"

if [ ! -f "backend/pom.xml" ]; then
    echo -e "${RED}✗ backend/pom.xml introuvable. Place ton projet Spring Boot dans backend/${NC}"
    exit 1
fi

if [ ! -f "frontend/package.json" ]; then
    echo -e "${RED}✗ frontend/package.json introuvable. Place ton projet Angular dans frontend/${NC}"
    exit 1
fi

echo -e "${GREEN}✓ Structure OK${NC}"

# ── 3. Build des images ──────────────────────────
echo -e "\n${YELLOW}[3/5] Build des images Docker...${NC}"
docker compose build --no-cache
echo -e "${GREEN}✓ Images buildées${NC}"

# ── 4. Démarrage des services ────────────────────
echo -e "\n${YELLOW}[4/5] Démarrage des conteneurs...${NC}"
docker compose up -d
echo -e "${GREEN}✓ Conteneurs démarrés${NC}"

# ── 5. Vérification du démarrage ─────────────────
echo -e "\n${YELLOW}[5/5] Attente du démarrage des services (60s max)...${NC}"
sleep 5

for i in $(seq 1 12); do
    if curl -sf http://localhost/api/actuator/health > /dev/null 2>&1; then
        echo -e "${GREEN}✓ Backend opérationnel${NC}"
        break
    fi
    if [ $i -eq 12 ]; then
        echo -e "${YELLOW}⚠ Backend pas encore prêt. Vérifie avec : docker compose logs backend${NC}"
    fi
    sleep 5
done

echo -e "\n${GREEN}═══════════════════════════════════════${NC}"
echo -e "${GREEN}   Déploiement terminé !               ${NC}"
echo -e "${GREEN}   Application disponible sur :        ${NC}"
echo -e "${GREEN}   http://$(hostname -I | awk '{print $1}')${NC}"
echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo ""
echo "Commandes utiles :"
echo "  docker compose logs -f          # Logs en temps réel"
echo "  docker compose logs backend     # Logs backend uniquement"
echo "  docker compose ps               # État des conteneurs"
echo "  docker compose down             # Arrêt des conteneurs"
