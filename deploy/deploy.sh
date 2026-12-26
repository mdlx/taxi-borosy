#!/usr/bin/env bash
# Construit les images ici, les envoie au VPS par SSH (sans registre), puis redémarre Taxi-Borosy.
# Ne touche à aucune autre application du serveur.
# Usage : VM_HOST=utilisateur@serveur SSH_KEY=~/.ssh/cle deploy/deploy.sh
set -euo pipefail
cd "$(dirname "$0")/.."
: "${VM_HOST:?VM_HOST manquant}" "${SSH_KEY:?SSH_KEY manquant}"
SSH_OPTS=(-i "$SSH_KEY" -o IdentitiesOnly=yes -o ConnectTimeout=20 -o ServerAliveInterval=15)
ARCHIVE="$(mktemp --suffix=.tgz)"
trap 'rm -f "$ARCHIVE"' EXIT

# Les images pèsent plus de 100 Mo : une connexion qui coupe reprend où elle en était.
envoyer() { # fichier local, chemin distant
  local essai somme
  somme="$(sha256sum "$1" | cut -d' ' -f1)"
  # Un reste d'envoi précédent fausserait la reprise.
  for essai in $(seq "${ESSAIS:-30}"); do
    ssh "${SSH_OPTS[@]}" "$VM_HOST" "rm -f '$2'" && break
    sleep "${PAUSE:-10}"
  done
  for essai in $(seq "${ESSAIS:-30}"); do
    if rsync --partial --inplace --append --timeout=60 -e "ssh ${SSH_OPTS[*]@Q}" "$1" "$VM_HOST:$2" &&
      # Fichier complet mais abîmé : on l'efface, sinon la reprise le garderait tel quel.
      echo "$somme  $2" | ssh "${SSH_OPTS[@]}" "$VM_HOST" "sha256sum -c --quiet || { rm -f '$2'; exit 1; }"; then
      return 0
    fi
    echo "Envoi interrompu (essai $essai), reprise…" >&2
    sleep "${PAUSE:-10}"
  done
  echo "ERREUR : envoi impossible, rien n'a été redémarré sur le serveur." >&2
  return 1
}

[ -z "$(git status --porcelain -- backend frontend deploy .dockerignore)" ] || { echo "ERREUR : changements non commités" >&2; exit 1; }
TAG="$(git rev-parse --short HEAD)"

docker build --platform linux/amd64 -t "taxi-borosy-api:$TAG" backend
docker build --platform linux/amd64 -t "taxi-borosy-web:$TAG" -f deploy/web.Dockerfile .
docker save "taxi-borosy-api:$TAG" "taxi-borosy-web:$TAG" | gzip > "$ARCHIVE"
envoyer "$ARCHIVE" /opt/taxi-borosy/images.tgz

scp "${SSH_OPTS[@]}" deploy/docker-compose.yml "$VM_HOST:/opt/taxi-borosy/"
ssh "${SSH_OPTS[@]}" "$VM_HOST" "set -e
  cd /opt/taxi-borosy
  gunzip -c images.tgz | docker load
  rm images.tgz
  sed -i '/^TAXI_BOROSY_TAG=/d' .env && echo 'TAXI_BOROSY_TAG=$TAG' >> .env
  docker compose up -d --wait --wait-timeout 240
  docker compose ps"
echo "Taxi-Borosy $TAG déployé."
