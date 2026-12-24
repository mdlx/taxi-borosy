# Données de démonstration : elles vident la base et créent des comptes au mot
# de passe public. `db:prepare` les charge sur une base neuve, donc aussi au
# premier démarrage en production, où elles ne doivent rien faire.
if Rails.env.production?
  puts "Seeds de démonstration ignorés en production."
  return
end

# Tout ou rien : un échec en cours de route ne laisse pas une base vidée.
ActiveRecord::Base.transaction do
  puts "Cleaning database..."
  Payment.destroy_all
  Reservation.destroy_all
  Parcel.destroy_all
  Trip.destroy_all
  Vehicle.destroy_all
  User.destroy_all

  puts "Creating Users..."
  manager = User.create!(
    first_name: "Jean",
    last_name: "Rakotomalala",
    email: "manager@taxiborosy.mg",
    phone_number: "+261 34 11 222 33",
    password: "password123",
    role: "manager"
  )

  owner1 = User.create!(
    first_name: "Hery",
    last_name: "Ranaivo",
    email: "owner1@taxiborosy.mg",
    phone_number: "+261 32 44 555 66",
    password: "password123",
    role: "vehicle_owner"
  )

  owner2 = User.create!(
    first_name: "Andry",
    last_name: "Rajaonarivelo",
    email: "owner2@taxiborosy.mg",
    phone_number: "+261 33 77 888 99",
    password: "password123",
    role: "vehicle_owner"
  )

  passenger = User.create!(
    first_name: "Faly",
    last_name: "Rasolofo",
    email: "passenger@taxiborosy.mg",
    phone_number: "+261 34 99 000 11",
    password: "password123",
    role: "passenger"
  )

  puts "Creating Vehicles..."
  sprinter1 = Vehicle.create!(
    owner: owner1,
    registration_number: "4521 TAB",
    brand: "Mercedes-Benz",
    model: "Sprinter 313 CDI",
    vehicle_type: "sprinter_19",
    total_seats: 19,
    status: "active",
    notes: "Véhicule climatisé, très bon état, sièges confort"
  )

  sprinter2 = Vehicle.create!(
    owner: owner1,
    registration_number: "8932 TBA",
    brand: "Volkswagen",
    model: "Crafter 2.5 TDI",
    vehicle_type: "sprinter_19",
    total_seats: 19,
    status: "active",
    notes: "Équipé galerie bagages renforcée"
  )

  hiace = Vehicle.create!(
    owner: owner2,
    registration_number: "1124 TAH",
    brand: "Toyota",
    model: "HiAce Grand Cabin",
    vehicle_type: "minibus_16",
    total_seats: 16,
    status: "active",
    notes: "Idéal pour ligne Antananarivo - Antsirabe / Fianar"
  )

  patrol = Vehicle.create!(
    owner: owner2,
    registration_number: "7762 TAD",
    brand: "Nissan",
    model: "Patrol GR 4x4",
    vehicle_type: "suv_7",
    total_seats: 7,
    status: "active",
    notes: "Spécial pistes Sud & Ouest (Morondava / Tsingy)"
  )

  puts "Creating Scheduled Trips..."
  trip1 = Trip.create!(
    vehicle: sprinter1,
    created_by: manager,
    departure_city: "Antananarivo",
    arrival_city: "Toamasina",
    departure_time: Time.current.tomorrow.change(hour: 7, min: 0),
    estimated_arrival_time: Time.current.tomorrow.change(hour: 14, min: 30),
    price_per_seat: 45000,
    status: "scheduled",
    notes: "Départ Gare Routière Maki Andohatapenaka - Quai 3"
  )

  trip2 = Trip.create!(
    vehicle: sprinter2,
    created_by: manager,
    departure_city: "Antananarivo",
    arrival_city: "Mahajanga",
    departure_time: Time.current.tomorrow.change(hour: 6, min: 30),
    estimated_arrival_time: Time.current.tomorrow.change(hour: 17, min: 0),
    price_per_seat: 55000,
    status: "scheduled",
    notes: "Départ Maki Andohatapenaka - Ligne RN4"
  )

  trip3 = Trip.create!(
    vehicle: hiace,
    created_by: manager,
    departure_city: "Antananarivo",
    arrival_city: "Fianarantsoa",
    departure_time: 1.hour.from_now,
    estimated_arrival_time: 9.hours.from_now,
    price_per_seat: 40000,
    status: "boarding",
    notes: "Embarquement en cours - Gare Routière Fasan'ny Karana"
  )

  trip4 = Trip.create!(
    vehicle: patrol,
    created_by: manager,
    departure_city: "Antananarivo",
    arrival_city: "Morondava",
    departure_time: 2.days.from_now.change(hour: 5, min: 30),
    estimated_arrival_time: 2.days.from_now.change(hour: 18, min: 0),
    price_per_seat: 75000,
    status: "scheduled",
    notes: "Trajet direct 4x4 tout confort"
  )

  puts "Creating Reservations with 30% advance deposit..."
  # Passenger booked seat 1 on Trip 1
  res1 = trip1.reservations.create!(
    user: passenger,
    seat_number: "1",
    passenger_name: "Faly Rasolofo",
    passenger_phone: "+261 34 99 000 11",
    passenger_cin: "101 221 445 612"
  )
  res1.confirm_deposit!(payment_method: "mvola", transaction_ref: "MVOLA-882190")

  # Other passengers
  res2 = trip1.reservations.create!(
    seat_number: "3",
    passenger_name: "Mamy Andrianaivoravelo",
    passenger_phone: "+261 32 11 234 56",
    passenger_cin: "101 554 892 110"
  )
  res2.confirm_deposit!(payment_method: "orange_money", transaction_ref: "OM-773124")

  res3 = trip1.reservations.create!(
    seat_number: "4",
    passenger_name: "Soa Rasoamanana",
    passenger_phone: "+261 33 05 918 27",
    passenger_cin: "101 992 314 556"
  )
  res3.confirm_deposit!(payment_method: "airtel_money", transaction_ref: "AM-551982")

  # On Trip 3 (boarding), seat 1 already boarded with 70% balance paid
  res_boarded = trip3.reservations.create!(
    seat_number: "1",
    passenger_name: "Tahina Randria",
    passenger_phone: "+261 34 77 111 22",
    passenger_cin: "201 445 119 883"
  )
  res_boarded.confirm_deposit!(payment_method: "mvola", transaction_ref: "MVOLA-339911")
  res_boarded.collect_remaining_and_board!(payment_method: "cash", collected_by: manager, transaction_ref: "CASH-GUICHET-01")

  puts "Creating Parcels..."
  Parcel.create!(
    trip: trip1,
    registered_by: manager,
    tracking_number: "COLIS-TANA-TOAM-001",
    sender_name: "Bao Sahondra",
    sender_phone: "+261 34 12 345 67",
    receiver_name: "Koto Raymond",
    receiver_phone: "+261 32 98 765 43",
    receiver_cin: "501 223 991 445",
    origin_city: "Antananarivo",
    destination_city: "Toamasina",
    description: "Carton de pièces détachées auto (filtres, bougies)",
    weight_kg: 8.5,
    price: 25000,
    status: "loaded",
    is_paid: true
  )

  Parcel.create!(
    trip: trip2,
    registered_by: manager,
    tracking_number: "COLIS-TANA-MAHA-002",
    sender_name: "Société Madapack",
    sender_phone: "+261 33 44 555 66",
    receiver_name: "Dr. Rakoto",
    receiver_phone: "+261 34 88 999 00",
    receiver_cin: "401 882 113 774",
    origin_city: "Antananarivo",
    destination_city: "Mahajanga",
    description: "Enveloppe scellée avec documents administratifs confidentiels",
    weight_kg: 0.5,
    price: 15000,
    status: "registered",
    is_paid: true
  )

  Parcel.create!(
    trip: trip3,
    registered_by: manager,
    tracking_number: "COLIS-TANA-FIAN-003",
    sender_name: "Voahirana R.",
    sender_phone: "+261 32 66 777 88",
    receiver_name: "Rivo Andriamanantena",
    receiver_phone: "+261 34 55 444 33",
    receiver_cin: "301 774 229 118",
    origin_city: "Antananarivo",
    destination_city: "Fianarantsoa",
    description: "Sac de vêtements traditionnels et artisanat",
    weight_kg: 12.0,
    price: 35000,
    status: "in_transit",
    is_paid: true
  )

  puts "Seed completed successfully!"
end
