# Mise en production (VPS partagé)

Même principe que Sekoly : une pile séparée dans `/opt/taxi-borosy`, avec
`taxi-borosy-web` (nginx : application et `/api`) et `taxi-borosy-api`. Elle réutilise le
Postgres et le Caddy d'AniCore. Le dépôt étant public, l'adresse du serveur n'y figure pas :

```bash
export VM_HOST=utilisateur@serveur SSH_KEY=~/.ssh/cle
```

## Première installation

1. DNS (zone `pettek.fr`) : enregistrement A `taxi-borosy` vers le serveur.
2. `deploy/setup-vm.sh` : secrets (`/opt/taxi-borosy/.env`), rôle et bases Postgres.
3. `deploy/deploy.sh`.
4. Ajouter `deploy/Caddyfile.snippet` au Caddyfile du serveur **et** à celui de `my-farm`.
   Comparer les deux d'abord : le serveur peut porter des réglages absents de `my-farm`.
   Caddy sert aussi AniCore, Bôsy et Sekoly : `caddy validate` avant `caddy reload`.
5. Premier chef de gare, dans une session SSH sur le serveur :
   ```bash
   read -rs MOT_DE_PASSE && export MOT_DE_PASSE
   docker exec -e MOT_DE_PASSE -e TELEPHONE=… -e PRENOM=… -e NOM=… taxi-borosy-api bin/rails chef_de_gare:creer
   ```
6. Ajouter `taxi_borosy_production`, `taxi-borosy/.env` et `taxi-borosy/docker-compose.yml` à
   `/opt/sauvegarde/github.sh`, et à sa copie `sekoliko/migration-ovh/sauvegarde-github.sh`.

Fait le 2026-12-25 : étapes 1 à 4 et 6.

## Mises à jour

`deploy/deploy.sh` ; les migrations passent au démarrage. Un envoi coupé par le réseau reprend seul. Retour arrière : remettre l'ancien
`TAXI_BOROSY_TAG` dans `/opt/taxi-borosy/.env`, puis `docker compose up -d` (sans effet sur
les migrations).

## Connexion à deux facteurs du chef de gare (SMS)

À la connexion, un chef de gare reçoit un code à 6 chiffres par SMS sur le
numéro de son compte (`TELEPHONE=…` à la création) et doit le saisir en plus
de son mot de passe. Le SMS part par le téléphone collecteur de Sekoly :
il faut la même clé partagée des deux côtés.

- Sekoly (`/opt/sekoly/.env`) : `PARTNER_SMS_KEY=<secret>` ; le téléphone
  collecteur est celui de `SEKOLY_SMS_SCHOOL`.
- Taxi-Borosy (`/opt/taxi-borosy/.env`) : `SEKOLY_SMS_URL=https://sekoly.pettek.fr`
  et `SEKOLY_SMS_KEY=<le même secret>`.

Sans ces variables côté Taxi-Borosy, la connexion du chef de gare reste
mot de passe seul (et les voyageurs, propriétaires ne sont jamais concernés).
