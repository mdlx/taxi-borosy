#!/usr/bin/env bash
# Première installation, une seule fois : dossier /opt/taxi-borosy, secrets, rôle et bases Postgres.
# Les secrets sont générés sur le serveur et n'en sortent pas. Relançable sans rien écraser.
# Usage : VM_HOST=utilisateur@serveur SSH_KEY=~/.ssh/cle deploy/setup-vm.sh
set -euo pipefail
: "${VM_HOST:?VM_HOST manquant}" "${SSH_KEY:?SSH_KEY manquant}"

ssh -i "$SSH_KEY" -o IdentitiesOnly=yes "$VM_HOST" 'bash -s' <<'REMOTE'
set -euo pipefail
sudo install -d -o "$USER" -g "$USER" -m 750 /opt/taxi-borosy
cd /opt/taxi-borosy
if [ ! -f .env ]; then
  umask 077
  cat > .env <<ENV
SECRET_KEY_BASE=$(openssl rand -hex 64)
DATABASE_PASSWORD=$(openssl rand -hex 24)
ENV
fi
PASSWORD="$(grep '^DATABASE_PASSWORD=' .env | cut -d= -f2)"
# </dev/null : sans cela, docker avale la suite de ce script, lu sur l'entrée standard.
psql() { docker exec anicore-cloud-sql-proxy-1 psql -U postgres -v ON_ERROR_STOP=1 "$@" </dev/null; }
if [ "$(psql -Atc "select 1 from pg_roles where rolname='taxi_borosy'")" != 1 ]; then
  # Par l'entrée standard : le mot de passe n'apparaît pas dans la liste des processus.
  echo "create role taxi_borosy login password '$PASSWORD';" | docker exec -i anicore-cloud-sql-proxy-1 psql -U postgres -v ON_ERROR_STOP=1
fi
for db in taxi_borosy_production taxi_borosy_production_cache taxi_borosy_production_queue taxi_borosy_production_cable; do
  if [ "$(psql -Atc "select 1 from pg_database where datname='$db'")" != 1 ]; then
    psql -c "create database $db owner taxi_borosy"
    psql -c "revoke connect on database $db from public"
  fi
done
echo "Installation prête dans /opt/taxi-borosy"
REMOTE
