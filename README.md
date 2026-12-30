# Taxi-Borosy 🇲🇬 (Transport Interurbain & Fret de Colis)

Application complète de gestion et de réservation de Taxi-brousse à Madagascar avec 3 rôles distincts (**Voyageur / Passager**, **Propriétaire de véhicule**, **Chef de Gare / Manager**), plan de cabine interactif, vente au guichet et transport de colis.

> **État actuel : application réservée aux guichets.** Les inscriptions et la réservation en ligne sont fermées, et le prix entier se règle à la gare, sans acompte. Pour ouvrir au public : `OUVERT_AU_PUBLIC=true` côté API et `VITE_OUVERT_AU_PUBLIC=true` au build du frontend.

## Architecture

- **Backend** : Ruby on Rails 8.0 API (`backend/`)
- **Tests** : RSpec Rails Suite (`bundle exec rspec`)
- **Base de données** : PostgreSQL 16
- **Frontend** : Ionic Framework 8 + Vue.js 3 + Pinia + Tailwind CSS (`frontend/`)
- **Authentification** : JWT avec contrôle d'accès basé sur les rôles (RBAC) ; connexion du chef de gare en deux étapes par code SMS (si la passerelle SMS Sekoly est configurée, voir [`deploy/README.md`](deploy/README.md))

---

## 👥 Les 3 Rôles & Comptes Démo

| Rôle | Mobile | Mot de passe | Rôle & Fonctionnalités |
| :--- | :--- | :--- | :--- |
| **👤 Voyageur (Passager)** | `034 99 000 11` | `password123` | Suivi de colis ; recherche et réservation une fois l'application ouverte au public |
| **🚐 Propriétaire de Véhicule** | `032 44 555 66` | `password123` | Gestion de sa flotte (Sprinter, Minibus, 4x4), plan de sièges, consultation des départs assignés, manifeste des passagers, recettes |
| **🏢 Chef de Gare (Manager)** | `034 11 222 33` | `password123` | Programmation des départs, vente des places, encaissement et embarquement, véhicules, guichet colis & fret, tableau de bord |

> 💡 **Démo en un clic** : en développement, une puce en haut de l'application bascule entre les 3 profils. Ces accès sans mot de passe **n'existent qu'en local** : l'API n'accepte `quick_demo_login` qu'en environnement de développement, et aucune variable ne peut le rouvrir en production.

---

## 🚀 Démarrage Rapide

### 1. Démarrer la Base de Données PostgreSQL
```bash
docker-compose up -d
```
*(PostgreSQL tourne sur le port local `5439` avec utilisateur `postgres` / mot de passe `postgres`)*

### 2. Démarrer le Backend Rails API
```bash
cd backend
bin/rails db:migrate
bin/rails db:seed
bin/rails server -p 3010
```

### 3. Lancer les Tests RSpec
```bash
cd backend
bundle exec rspec
```

### 4. Démarrer le Frontend Ionic Vue
```bash
cd frontend
npm install
npm run dev
```
Ouvrez votre navigateur sur `http://localhost:5173`.

---

## 🚢 Production

- **Déploiement** : deux images Docker sur un VPS partagé, voir [`deploy/README.md`](deploy/README.md).
- **Bases** : quatre bases (principale, cache, queue, cable), créées au premier démarrage. Les seeds de démonstration n'y font rien.
- **Premier chef de gare** (l'inscription publique ne le permet pas) :
  ```bash
  TELEPHONE=… MOT_DE_PASSE=… PRENOM=… NOM=… bin/rails chef_de_gare:creer
  ```

---

## 🎯 Fonctionnalités Clés Implémentées

1. **Vente au guichet** :
   - Une ou plusieurs places, payées en entier (espèces, MVola, Orange Money, Airtel Money) ou réservées sans encaisser.
   - Un billet annulé indique la somme à rendre et remet la place en vente.
2. **Plan de Cabine Interactif (Seat Map)** :
   - Mercedes Sprinter (19 places), Minibus HiAce (16 places), 4x4 (7 places).
   - Choix de la place avec mise à jour des places occupées en direct.
3. **Manifeste & Guichet d'Embarquement** :
   - Liste des passagers par voyage avec calcul en temps réel des encaissements.
   - Encaisser, embarquer ou annuler en glissant une ligne ; scanner de QR code.
   - Avancement du départ : embarquement, parti, terminé.
4. **Transport & Suivi de Colis** :
   - Enregistrement au comptoir avec code unique `COLIS-XXXXXX`.
   - Suivi public en direct (Enregistré ➔ Chargé ➔ En route ➔ Arrivé ➔ Remis).
