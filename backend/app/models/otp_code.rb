# Code à usage unique envoyé par SMS pour la connexion d'un chef de gare.
# Seule l'empreinte HMAC du code est en base : une fuite de la table ne
# permet pas de se connecter.
class OtpCode < ApplicationRecord
  belongs_to :user

  PURPOSE = "login"
  TTL = 10.minutes
  MAX_ATTEMPTS = 5
  # Trois codes par quart d'heure : de quoi rater un SMS, pas d'inonder un
  # téléphone (et de payer des SMS) avec un mot de passe volé.
  PER_15_MINUTES = 3
  PER_DAY = 10

  scope :valides, -> { where(consumed_at: nil).where("expires_at > ?", Time.current) }

  # Renvoie le code en clair (pour le SMS seulement), ou nil si le plafond
  # d'envoi est atteint. Un nouveau code périme le précédent.
  def self.emettre(user, purpose: PURPOSE)
    return nil if trop_de_codes?(user, purpose)

    code = format("%06d", SecureRandom.random_number(1_000_000))
    transaction do
      where(user: user, purpose: purpose, consumed_at: nil).update_all(consumed_at: Time.current)
      create!(user: user, purpose: purpose, code_digest: empreinte(user, code), expires_at: TTL.from_now)
    end
    code
  end

  # Un code ne sert qu'une fois ; au-delà de MAX_ATTEMPTS, il est brûlé.
  def self.verifier(user, saisie, purpose: PURPOSE)
    code = where(user: user, purpose: purpose).valides.order(created_at: :desc).first
    return false unless code

    if code.attempts >= MAX_ATTEMPTS
      code.update!(consumed_at: Time.current)
      return false
    end

    if ActiveSupport::SecurityUtils.secure_compare(code.code_digest, empreinte(user, saisie.to_s.gsub(/\D/, "")))
      code.update!(consumed_at: Time.current)
      true
    else
      code.increment!(:attempts)
      code.update!(consumed_at: Time.current) if code.attempts >= MAX_ATTEMPTS
      false
    end
  end

  def self.trop_de_codes?(user, purpose)
    recents = where(user: user, purpose: purpose)
    recents.where("created_at > ?", 15.minutes.ago).count >= PER_15_MINUTES ||
      recents.where("created_at > ?", 24.hours.ago).count >= PER_DAY
  end

  def self.empreinte(user, code)
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, "#{user.id}:#{code}")
  end
end
