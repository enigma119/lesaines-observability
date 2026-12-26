#!/bin/bash

# Script de déploiement de la stack d'observabilité
# Usage: ./deploy.sh [production|staging]

set -euo pipefail

ENVIRONMENT=${1:-production}

# Configuration du serveur - À DÉFINIR AVANT UTILISATION
# Peut être défini via variables d'environnement ou fichier .deploy.env
SERVER_USER="${DEPLOY_USER:-deploy}"
SERVER_HOST="${DEPLOY_HOST:-your-server-ip}"
REMOTE_DIR="${DEPLOY_DIR:-~/observability}"
GRAFANA_URL="${GRAFANA_URL:-https://your-monitoring-url.com}"

# Charger la config locale si elle existe
if [ -f .deploy.env ]; then
    source .deploy.env
fi

# Vérifier que le serveur est configuré
if [ "$SERVER_HOST" = "your-server-ip" ]; then
    echo "❌ Erreur: SERVER_HOST n'est pas configuré!"
    echo "   Créez un fichier .deploy.env avec:"
    echo "   DEPLOY_HOST=votre-ip-serveur"
    echo "   DEPLOY_USER=deploy"
    exit 1
fi

echo "🚀 Déploiement de la stack d'observabilité sur $ENVIRONMENT"
echo "   Serveur: $SERVER_USER@$SERVER_HOST"

# Vérifier que .env existe
if [ ! -f .env ]; then
    echo "❌ Erreur: Le fichier .env n'existe pas!"
    echo "   Copiez .env.example vers .env et configurez vos variables."
    exit 1
fi

# Vérifier que le mot de passe Grafana a été changé
if grep -q "GRAFANA_ADMIN_PASSWORD=change-me-in-production" .env; then
    echo "⚠️  ATTENTION: Le mot de passe Grafana n'a pas été changé!"
    read -p "Continuer quand même? (y/N) " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# Vérifier que alertmanager.yml existe
if [ ! -f alertmanager/alertmanager.yml ]; then
    echo "❌ Erreur: alertmanager/alertmanager.yml n'existe pas!"
    echo "   Copiez alertmanager/alertmanager.yml.example vers alertmanager/alertmanager.yml"
    echo "   et configurez vos credentials SMTP."
    exit 1
fi

echo "📦 Création de l'archive..."
tar czf observability.tar.gz \
    docker-compose.yml \
    .env \
    prometheus/ \
    loki/ \
    promtail/ \
    alertmanager/ \
    grafana/

echo "📤 Upload vers le serveur..."
scp observability.tar.gz ${SERVER_USER}@${SERVER_HOST}:~/

echo "🔧 Configuration sur le serveur..."
ssh ${SERVER_USER}@${SERVER_HOST} << 'ENDSSH'
    set -e

    # Créer le répertoire
    mkdir -p ~/observability
    cd ~/observability

    # Extraire l'archive
    tar xzf ~/observability.tar.gz
    rm ~/observability.tar.gz

    # Créer le réseau Docker si nécessaire
    docker network create monitoring 2>/dev/null || true

    # Arrêter les anciens containers
    docker compose down 2>/dev/null || true

    # Démarrer la stack
    docker compose up -d

    # Attendre que tout soit prêt
    echo "⏳ Attente du démarrage des services..."
    sleep 10

    # Vérifier l'état
    docker compose ps

    echo "✅ Déploiement terminé!"
ENDSSH

# Nettoyer l'archive locale
rm observability.tar.gz

echo ""
echo "✨ Déploiement réussi!"
echo "🌐 Accédez à Grafana sur: $GRAFANA_URL"
echo ""
echo "📊 Identifiants Grafana:"
echo "   Utilisateur: admin"
echo "   Mot de passe: (défini dans .env)"
