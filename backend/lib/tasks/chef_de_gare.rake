namespace :chef_de_gare do
  desc "Crée un compte chef de gare (TELEPHONE, MOT_DE_PASSE, PRENOM, NOM)"
  task creer: :environment do
    mot_de_passe = ENV.fetch("MOT_DE_PASSE")
    abort "Mot de passe trop court : 12 caractères minimum." if mot_de_passe.length < 12

    user = User.create!(
      password: mot_de_passe,
      first_name: ENV.fetch("PRENOM"),
      last_name: ENV.fetch("NOM"),
      phone_number: ENV.fetch("TELEPHONE"),
      role: "manager"
    )
    puts "Compte chef de gare créé : #{user.phone_number}"
  end
end
