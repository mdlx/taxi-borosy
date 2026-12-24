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
   docker exec -e MOT_DE_PASSE -e EMAIL=… -e PRENOM=… -e NOM=… -e TELEPHONE=… taxi-borosy-api bin/rails chef_de_gare:creer
   ```
6. Ajouter `taxi_borosy_production` à la liste de `/opt/sauvegarde/sauvegarde.sh`.

## Mises à jour

`deploy/deploy.sh` ; les migrations passent au démarrage. Retour arrière : remettre l'ancien
`TAXI_BOROSY_TAG` dans `/opt/taxi-borosy/.env`, puis `docker compose up -d` (sans effet sur
les migrations).
