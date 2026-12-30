require "net/http"
require "json"

# Envoie un SMS par le téléphone collecteur de Sekoly (son API partenaire).
# Le téléphone relève la file toutes les vingt secondes : le code part vite,
# sans fournisseur SMS payant. Renvoie true si le SMS est déposé.
class SmsSender
  def self.configured?
    Rails.configuration.x.sms_url.present? && Rails.configuration.x.sms_key.present?
  end

  def self.deliver(to:, body:, key:)
    return false unless configured?

    uri = URI.parse("#{Rails.configuration.x.sms_url.to_s.chomp("/")}/api/v1/partner/sms")
    requete = Net::HTTP::Post.new(uri)
    requete["Content-Type"] = "application/json"
    requete["X-Partner-Key"] = Rails.configuration.x.sms_key.to_s
    requete.body = { to: to, body: body, key: key }.to_json

    reponse = Net::HTTP.start(uri.host, uri.port, use_ssl: uri.scheme == "https",
                              open_timeout: 3, read_timeout: 5) do |http|
      http.request(requete)
    end
    reponse.code.to_i.between?(200, 299)
  rescue StandardError => e
    # Jamais le corps ni le numéro dans les journaux : le message porte le code.
    Rails.logger.warn("SMS non déposé (#{e.class})")
    false
  end
end
