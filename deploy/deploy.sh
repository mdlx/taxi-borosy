#!/usr/bin/env bash
# Construit les images ici, les envoie au VPS par SSH (sans registre), puis redémarre Taxi-Borosy.
# Ne touche à aucune autre application du serveur.
# Usage : VM_HOST=utilisateur@serveur SSH_KEY=~/.ssh/cle deploy/deploy.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${VM_HOST:?VM_HOST manquant}" "${SSH_KEY:?SSH_KEY manquant}"
SSH_OPTS=(-i "$SSH_KEY" -o IdentitiesOnly=yes)

[ -z "$(git status --porcelain -- backend frontend deploy .dockerignore)" ] || { echo "ERREUR : changements non commités" >&2; exit 1; }
TAG="$(git rev-parse --short HEAD)"

docker build --platform linux/amd64 -t "taxi-borosy-api:$TAG" backend
docker build --platform linux/amd64 -t "taxi-borosy-web:$TAG" -f deploy/web.Dockerfile .
docker save "taxi-borosy-api:$TAG" "taxi-borosy-web:$TAG" | gzip | ssh "${SSH_OPTS[@]}" "$VM_HOST" 'gunzip | docker load'

scp "${SSH_OPTS[@]}" deploy/docker-compose.yml "$VM_HOST:/opt/taxi-borosy/"
ssh "${SSH_OPTS[@]}" "$VM_HOST" "set -e
  cd /opt/taxi-borosy
  sed -i '/^TAXI_BOROSY_TAG=/d' .env && echo 'TAXI_BOROSY_TAG=$TAG' >> .env
  docker compose up -d --wait --wait-timeout 240
  docker compose ps"
echo "Taxi-Borosy $TAG déployé."
