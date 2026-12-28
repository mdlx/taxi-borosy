class JsonWebToken
  # Pas de valeur de repli : une configuration cassée doit échouer au
  # démarrage. Un littéral ici rendrait chaque jeton forgable par quiconque
  # lit le dépôt.
  SECRET_KEY = Rails.application.secret_key_base

  # Durée de vie d'un jeton, en heures. Un guichet ne doit pas rester
  # connecté une semaine après avoir fermé la caisse.
  DUREE_HEURES = Integer(ENV.fetch("JWT_EXPIRES_HOURS", "24"))

  def self.encode(payload, exp = DUREE_HEURES.hours.from_now)
    payload[:exp] = exp.to_i
    JWT.encode(payload, SECRET_KEY, "HS256")
  end

  def self.decode(token)
    decoded = JWT.decode(token, SECRET_KEY, true, algorithms: [ "HS256" ])[0]
    HashWithIndifferentAccess.new(decoded)
  rescue JWT::DecodeError, JWT::ExpiredSignature, JWT::IncorrectAlgorithm
    nil
  end
end
