#!/bin/bash

# Script de rebuild Docker - Préserve les données de la BDD
# Usage: ./rebuild-docker.sh [options]
# Options:
#   --no-cache    Rebuild sans utiliser le cache Docker
#   --frontend    Rebuild uniquement le frontend
#   --backend     Rebuild uniquement le backend
#   --all         Rebuild tout (défaut)

set -e  # Arrête le script en cas d'erreur

echo "🐳 Script de rebuild Docker pour VieProLogiciel"
echo "================================================"
echo ""

# Couleurs pour l'affichage
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Fonction pour afficher les messages
info() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Vérifier que Docker est en cours d'exécution
if ! docker info > /dev/null 2>&1; then
    error "Docker n'est pas en cours d'exécution. Veuillez démarrer Docker Desktop."
    exit 1
fi

# Options par défaut
NO_CACHE=""
SERVICE=""

# Parser les arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --no-cache)
            NO_CACHE="--no-cache"
            info "Mode no-cache activé"
            shift
            ;;
        --frontend)
            SERVICE="frontend"
            info "Rebuild uniquement du frontend"
            shift
            ;;
        --backend)
            SERVICE="backend-passeport-vie-pro"
            info "Rebuild uniquement du backend"
            shift
            ;;
        --all)
            SERVICE=""
            info "Rebuild de tous les services"
            shift
            ;;
        *)
            error "Option inconnue: $1"
            echo "Usage: $0 [--no-cache] [--frontend|--backend|--all]"
            exit 1
            ;;
    esac
done

# Afficher l'état actuel
info "État actuel des conteneurs:"
docker-compose ps

echo ""
warn "⚠️  Les données de la base de données seront PRÉSERVÉES"
warn "⚠️  Seules les images applicatives seront reconstruites"
echo ""

# Demander confirmation
read -p "Voulez-vous continuer? (o/N) " -n 1 -r
echo
if [[ ! $REPLY =~ ^[OoYy]$ ]]; then
    info "Opération annulée"
    exit 0
fi

echo ""
info "Début du rebuild..."

# Si un service spécifique est sélectionné
if [ -n "$SERVICE" ]; then
    info "Arrêt du service: $SERVICE"
    docker-compose stop $SERVICE
    
    info "Rebuild de l'image: $SERVICE"
    docker-compose build $NO_CACHE $SERVICE
    
    info "Redémarrage du service: $SERVICE"
    docker-compose up -d $SERVICE
else
    # Rebuild de tous les services (sauf la BDD)
    info "Arrêt des services applicatifs (la BDD reste active)"
    docker-compose stop backend-passeport-vie-pro frontend
    
    info "Rebuild des images"
    docker-compose build $NO_CACHE backend-passeport-vie-pro frontend
    
    info "Redémarrage des services"
    docker-compose up -d
fi

echo ""
info "✅ Rebuild terminé avec succès!"
echo ""

# Afficher l'état final
info "État final des conteneurs:"
docker-compose ps

echo ""
info "Logs du backend (Ctrl+C pour quitter):"
docker-compose logs -f --tail=50 backend-passeport-vie-pro

