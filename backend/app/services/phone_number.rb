# Le numéro de mobile sert d'identifiant de connexion : « 034 11 222 33 »,
# « +261 34 11 222 33 » et « 00261341122233 » doivent désigner le même compte.
class PhoneNumber
  # Forme internationale (+261341122233), ou nil si ce n'est pas un numéro.
  def self.normalize(saisie)
    numero = saisie.to_s.gsub(/[^\d+]/, "").sub(/\A00/, "+")

    if (mobile = numero[/\A(?:\+?261)?0?(3\d{8})\z/, 1])
      "+261#{mobile}"
    elsif numero.match?(/\A\+(?!261)[1-9]\d{7,14}\z/)
      numero
    end
  end

  # Pour un numéro noté au guichet : mis en forme si possible, gardé sinon.
  def self.tidy(saisie)
    normalize(saisie) || saisie.to_s.strip.presence
  end
end
