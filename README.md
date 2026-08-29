# Taxi-Borosy 🇲🇬 (Transport Interurbain & Fret de Colis)

Application complète de gestion et de réservation de Taxi-brousse à Madagascar avec 3 rôles distincts (**Voyageur / Passager**, **Propriétaire de véhicule**, **Chef de Gare / Manager**), plan de cabine interactif, validation par **acompte de 30%** obligatoire, et transport de colis.

## Architecture

- **Backend** : Ruby on Rails 8.0 API (`backend/`)
- **Tests** : RSpec Rails Suite (18 tests complets)
- **Base de données** : PostgreSQL 16
- **Frontend** : Ionic Framework 8 + Vue.js 3 + Pinia + Tailwind CSS (`frontend/`)
- **Authentification** : JWT avec contrôle d'accès basé sur les rôles (RBAC)

---

## 👥 Les 3 Rôles & Comptes Démo

| Rôle | Email | Mot de passe | Rôle & Fonctionnalités |
| :--- | :--- | :--- | :--- |
| **👤 Voyageur (Passager)** | `passenger@taxiborosy.mg` | `password123` | Recherche de trajets, sélection de place sur plan, règlement de 30% d'acompte (MVola, Orange Money), QR Code billet, suivi colis |
| **🚐 Propriétaire de Véhicule** | `owner1@taxiborosy.mg` | `password123` | Gestion de sa flotte (Sprinter, Minibus, 4x4), plan de sièges, consultation des départs assignés, manifeste des passagers, recettes |
| **🏢 Chef de Gare (Manager)** | `manager@taxiborosy.mg` | `password123` | Programmation des départs, guichet d'embarquement (encaissement du solde de 70% et check-in), guichet colis & fret, tableau de bord |

> 💡 **Bandeau Démo 1-Clic** : En haut de l'application, un bandeau permet de basculer instantanément entre les 3 profils en un seul clic !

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

## 🎯 Fonctionnalités Clés Implémentées

1. **Règle Métier Acompte 30% / Solde 70%** :
   - Calcul automatique et transparent du tarif.
   - 30% payé immédiatement par le passager (Mobile Money : MVola, Orange Money, Airtel Money).
   - 70% restant dû à la gare routière, encaissé au guichet lors de l'embarquement.
2. **Plan de Cabine Interactif (Seat Map)** :
   - Mercedes Sprinter (19 places), Minibus HiAce (16 places), 4x4 (7 places).
   - Choix de la place avec mise à jour des places occupées en direct.
3. **Manifeste & Guichet d'Embarquement** :
   - Liste des passagers par voyage avec calcul en temps réel des encaissements.
   - Bouton guichet manager : *"Encaisser 70% & Embarquer"* en 1 clic.
4. **Transport & Suivi de Colis** :
   - Enregistrement au comptoir avec code unique `COLIS-XXXXXX`.
   - Suivi public en direct (Enregistré ➔ Chargé ➔ En route ➔ Arrivé ➔ Remis).
