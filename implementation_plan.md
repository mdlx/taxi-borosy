> Plan d'origine. L'acompte de 30 % est désactivé et l'e-mail supprimé depuis : voir le README.

# Projet Taxi-Borosy : Plateforme & Application Mobile de Transport Interurbain (Taxi-brousse)

Plateforme complète de gestion et de réservation de transport interurbain avec 3 types de comptes et rôles distincts :
1. **Compte Utilisateur (Voyageur / Passager)** : Recherche de trajets, sélection visuelle de la place sur le plan du véhicule, paiement d'acompte de 30% pour valider le billet, consultation de ses réservations et suivi de colis.
2. **Compte Propriétaire de véhicule** : Enregistrement et gestion de ses véhicules (caractéristiques, immatriculation, plan de sièges), suivi des voyages assignés à ses véhicules, consultation du taux de remplissage, du manifeste des passagers et des revenus générés.
3. **Compte Manager (Gestionnaire de Coopérative / Chef de Gare)** :
   - Gestion globale de la flotte et validation des véhicules des propriétaires.
   - Programmation et planification de tous les départs (affectation des véhicules, horaires, tarifs).
   - Gestion du guichet physique & embarquement : encaissement du solde restant (70%), pointage des passagers sur le manifeste.
   - Gestion complète du fret et transport de colis (enregistrement au guichet, assignation à un départ, remise au destinataire).
   - Tableau de bord des statistiques et finances de la coopérative.

---

## Matrice des Rôles & Permissions

| Fonctionnalité | Utilisateur (Voyageur) | Propriétaire | Manager (Coopérative) |
| :--- | :---: | :---: | :---: |
| Rechercher un trajet & voir les départs | ✅ | ✅ | ✅ |
| Choisir son siège & Payer l'acompte 30% | ✅ | ❌ | ✅ (Guichet) |
| Ajouter / modifier ses propres véhicules | ❌ | ✅ | ✅ (Supervision) |
| Définir la configuration des sièges (layout) | ❌ | ✅ | ✅ |
| Programmer / annuler un départ (Trip) | ❌ | ❌ | ✅ |
| Consulter le manifeste des passagers | ❌ | ✅ (Ses véhicules) | ✅ (Tous les voyages) |
| Encaisser le solde 70% & Valider l'embarquement | ❌ | ❌ | ✅ |
| Enregistrer et expédier un colis | Suivi public | ❌ | ✅ |
| Tableau de bord financier & rapports | ❌ | ✅ (Revenus véhicule) | ✅ (Global coopérative) |

---

## Architecture Globale

```mermaid
graph TD
    subgraph Frontend["Frontend Mobile & Web (Ionic 8 + Vue 3 + Tailwind)"]
        UI_User["Espace Voyageur (Recherche, Plan des Sièges, Billet 30%)"]
        UI_Owner["Espace Propriétaire (Mes Véhicules, Suivi Départs, Manifestes, Revenus)"]
        UI_Manager["Espace Manager (Programmation, Guichet, Encaissement 70%, Colis, Stats)"]
        Pinia["State Management (Pinia + Axios Auth JWT)"]
    end

    subgraph Backend["Backend (Rails 8 API + PostgreSQL)"]
        API_Auth["Auth & Roles Controller (JWT Token + Rôles user / owner / manager)"]
        API_Vehicles["Vehicles Controller (CRUD Flotte & Disposition Sièges)"]
        API_Trips["Trips Controller (Programmation Départs & Recherche)"]
        API_Reservations["Reservations Controller (Verrouillage Siège & Calcul 30%/70%)"]
        API_Checkin["Check-in & Payments (Validation solde 70% & Embarquement)"]
        API_Parcels["Parcels Controller (Enregistrement Guichet & Suivi Colis)"]
        API_Manifest["Manifest Controller (Liste d'embarquement & Export)"]
    end

    subgraph DB["Base de Données PostgreSQL"]
        Users[(Users: user, owner, manager)]
        Vehicles[(Vehicles: Propriétaire, Immat, Modèle, Layout Sièges)]
        Trips[(Trips: Départ, Destination, Date, Véhicule, Tarif)]
        Reservations[(Reservations: Siège, Passager, Acompte 30%, Solde 70%, Statut)]
        Payments[(Payments: Transactions Acompte & Solde)]
        Parcels[(Parcels: Colis, Expéditeur, Destinataire, Poids, Statut)]
    end

    UI_User --> Pinia
    UI_Owner --> Pinia
    UI_Manager --> Pinia
    Pinia --> Backend
    Backend --> DB
```

---

## Schéma de Données (PostgreSQL)

```mermaid
erDiagram
    USERS ||--o{ VEHICLES : "possède si owner"
    USERS ||--o{ RESERVATIONS : "réserve si user"
    USERS ||--o{ TRIPS : "créé par manager"
    VEHICLES ||--o{ TRIPS : "assigné à"
    TRIPS ||--o{ RESERVATIONS : "contient"
    TRIPS ||--o{ PARCELS : "transporte"
    RESERVATIONS ||--o{ PAYMENTS : "règlement"

    USERS {
        uuid id PK
        string password_digest
        string first_name
        string last_name
        string phone_number
        string role "passenger | vehicle_owner | manager"
        datetime created_at
    }

    VEHICLES {
        uuid id PK
        uuid owner_id FK
        string registration_number
        string brand
        string model
        string vehicle_type "sprinter_19 | minibus_16 | suv_7 | custom"
        integer total_seats
        jsonb seat_layout
        string status "active | maintenance | inactive"
    }

    TRIPS {
        uuid id PK
        uuid vehicle_id FK
        uuid created_by_manager_id FK
        string departure_city
        string arrival_city
        datetime departure_time
        datetime estimated_arrival_time
        decimal price_per_seat
        string status "scheduled | boarding | in_transit | completed | cancelled"
    }

    RESERVATIONS {
        uuid id PK
        uuid trip_id FK
        uuid user_id FK
        string seat_number
        string passenger_name
        string passenger_phone
        string passenger_cin
        string booking_code
        decimal total_amount
        decimal deposit_amount "30%"
        decimal remaining_amount "70%"
        string status "pending | confirmed | boarded | cancelled"
        string payment_status "pending_deposit | deposit_paid | fully_paid"
    }

    PAYMENTS {
        uuid id PK
        uuid reservation_id FK
        uuid collected_by_id FK
        decimal amount
        string payment_type "deposit_30 | remaining_70"
        string payment_method "orange_money | mvola | airtel_money | cash"
        string transaction_ref
        string status "completed | pending | failed"
    }

    PARCELS {
        uuid id PK
        uuid trip_id FK
        uuid registered_by_manager_id FK
        string tracking_number
        string sender_name
        string sender_phone
        string receiver_name
        string receiver_phone
        string receiver_cin
        string origin_city
        string destination_city
        string description
        decimal weight_kg
        decimal price
        string status "registered | loaded | in_transit | arrived | delivered"
        boolean is_paid
    }
```

---

## Proposed Changes

### Structure du projet (Monorepo)
```
taxi-borosy/
├── backend/               # Rails 8 API + PostgreSQL
│   ├── app/
│   │   ├── controllers/api/v1/
│   │   │   ├── auth_controller.rb
│   │   │   ├── users_controller.rb
│   │   │   ├── vehicles_controller.rb
│   │   │   ├── trips_controller.rb
│   │   │   ├── reservations_controller.rb
│   │   │   ├── payments_controller.rb
│   │   │   ├── checkin_controller.rb
│   │   │   ├── parcels_controller.rb
│   │   │   └── manifests_controller.rb
│   │   ├── models/
│   │   │   ├── user.rb
│   │   │   ├── vehicle.rb
│   │   │   ├── trip.rb
│   │   │   ├── reservation.rb
│   │   │   ├── payment.rb
│   │   │   └── parcel.rb
│   │   └── services/
│   │       ├── seat_layout_service.rb
│   │       └── payment_calculator_service.rb
│   ├── db/migrate/
│   ├── config/routes.rb
│   └── spec/
├── frontend/              # Ionic 8 + Vue 3 (Vite + Pinia + Tailwind / Ionic)
│   ├── src/
│   │   ├── components/
│   │   │   ├── SeatMap.vue          # Grille visuelle dynamique (choix ou statut)
│   │   │   ├── TripCard.vue         # Carte d'un départ
│   │   │   ├── ManifestTable.vue    # Liste d'embarquement avec action encaissement/pointage
│   │   │   ├── ParcelTracker.vue    # Composant de suivi de colis
│   │   │   └── HeaderNav.vue        # Navigation adaptative selon le rôle (User / Owner / Manager)
│   │   ├── views/
│   │   │   ├── auth/
│   │   │   │   ├── Login.vue        # Connexion avec redirection selon rôle
│   │   │   │   └── Register.vue     # Inscription Voyageur ou Propriétaire
│   │   │   ├── user/                # ESPACE VOYAGEUR
│   │   │   │   ├── SearchTrips.vue  # Recherche et sélection d'un trajet
│   │   │   │   ├── SelectSeat.vue   # Choix du siège sur le plan du véhicule
│   │   │   │   ├── Checkout.vue     # Paiement de l'acompte de 30%
│   │   │   │   ├── MyTickets.vue    # Billets numériques avec QR Code
│   │   │   │   └── ParcelTrack.vue  # Suivi public de colis
│   │   │   ├── owner/               # ESPACE PROPRIÉTAIRE
│   │   │   │   ├── FleetList.vue    # Liste de mes véhicules
│   │   │   │   ├── AddVehicle.vue   # Ajout véhicule + configuration du plan de sièges
│   │   │   │   ├── MyTrips.vue      # Voyages assignés à mes véhicules
│   │   │   │   └── VehicleStats.vue # Taux de remplissage et revenus
│   │   │   └── manager/             # ESPACE MANAGER / COOPÉRATIVE
│   │   │       ├── Dashboard.vue    # Vue d'ensemble gare / coopérative
│   │   │       ├── ScheduleTrip.vue # Programmer un nouveau départ
│   │   │       ├── TripBoard.vue    # Tableau des départs du jour
│   │   │       ├── Manifest.vue     # Manifeste d'embarquement, encaissement solde 70%, check-in
│   │   │       ├── ParcelDesk.vue   # Guichet Colis (enregistrement, chargement, remise)
│   │   │       └── VehiclesMgmt.vue # Supervision de l'ensemble des véhicules
│   │   ├── stores/
│   │   │   ├── auth.js
│   │   │   ├── trips.js
│   │   │   ├── vehicles.js
│   │   │   ├── bookings.js
│   │   │   └── parcels.js
│   │   └── services/api.js
└── README.md
```

---

## Verification Plan

### Automated Tests
1. **Backend Tests (RSpec / Rails API)** :
   - Tests d'autorisation selon les rôles : un `user` ne peut pas programmer un départ, un `owner` ne voit que ses véhicules, un `manager` peut créer des départs et valider le check-in.
   - Tests de calcul : Vérification que l'acompte `deposit_amount` est exactement 30% et le solde `remaining_amount` 70%.
   - Tests de non-surbooking : Tentative de double réservation d'un même siège sur un même trajet.
   - Commande : `cd backend && bundle exec rspec` ou `bin/rails test`.

2. **Frontend Tests & Build** :
   - Compilation TypeScript / Vite : `cd frontend && npm run build`.

### Manual Verification Flow
1. **Compte Manager** :
   - Connexion en tant que Manager.
   - Programmation d'un départ (ex: Antananarivo -> Majunga à 07h00 avec le véhicule Sprinter 19 places).
2. **Compte Utilisateur (Voyageur)** :
   - Inscription / Connexion en tant que Passager.
   - Recherche du départ Antananarivo -> Majunga.
   - Choix du siège n°4 sur le plan de cabine interactif.
   - Paiement de l'acompte de 30% (ex: 15 000 Ar sur un billet à 50 000 Ar).
   - Réception du billet confirmé avec QR code et mention du solde de 35 000 Ar à payer au départ.
3. **Compte Propriétaire** :
   - Connexion en tant que Propriétaire du Sprinter.
   - Constat de la réservation du siège n°4 sur son tableau de bord et dans son manifeste.
4. **Guichet / Embarquement (Manager)** :
   - Le Manager ouvre le manifeste du voyage.
   - Il sélectionne le passager, encaisse les 70% restants (35 000 Ar) et valide l'embarquement (`boarded`).
   - Le Manager enregistre ensuite un colis au guichet pour ce voyage et le passe au statut `loaded`.
