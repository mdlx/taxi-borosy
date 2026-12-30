require "rails_helper"

# Connexion à deux facteurs du chef de gare : le mot de passe ouvre la
# demande de code, le code reçu par SMS ouvre la session.
RSpec.describe "Api::V1 · OTP du chef de gare", type: :request do
  let!(:manager) do
    User.create!(first_name: "M", last_name: "G", phone_number: "034 60 200 01",
                 password: "password123", role: "manager")
  end
  let!(:passenger) do
    User.create!(first_name: "P", last_name: "V", phone_number: "034 60 200 02",
                 password: "password123", role: "passenger")
  end

  let(:sms_envoyes) { [] }

  before do
    allow(Rails.configuration.x).to receive(:sms_url).and_return("https://sekoly.example")
    allow(Rails.configuration.x).to receive(:sms_key).and_return("cle-de-test")
    allow(SmsSender).to receive(:deliver) do |to:, body:, key:|
      sms_envoyes << { to: to, body: body, key: key }
      true
    end
  end

  def demander_code(utilisateur = manager)
    sms_envoyes.clear
    post "/api/v1/auth/login", params: { phone_number: utilisateur.phone_number, password: "password123" }
    sms_envoyes.last[:body][/(\d{6})/, 1]
  end

  def valider_code(code, utilisateur = manager)
    post "/api/v1/auth/login",
         params: { phone_number: utilisateur.phone_number, password: "password123", otp: code }
  end

  it "envoie un code par SMS et ne délivre pas de jeton sans lui" do
    code = demander_code

    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["otp_required"]).to be(true)
    expect(json["token"]).to be_nil
    expect(json["message"]).to include("SMS")

    expect(code).to match(/\A\d{6}\z/)
    expect(sms_envoyes.size).to eq(1)
    expect(sms_envoyes.first[:to]).to eq(manager.phone_number)
    expect(sms_envoyes.first[:body]).to include(code)
  end

  it "ouvre la session avec le bon code, une seule fois" do
    code = demander_code

    valider_code(code)
    expect(response).to have_http_status(:ok)
    json = JSON.parse(response.body)
    expect(json["token"]).to be_present
    expect(json["user"]["role"]).to eq("manager")

    # Rejouer le même code ne rouvre rien.
    valider_code(code)
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)["otp_required"]).to be(true)
    expect(JSON.parse(response.body)["token"]).to be_nil
  end

  it "refuse un mauvais code et compte les essais" do
    demander_code

    valider_code("000000")
    expect(response).to have_http_status(:unauthorized)
    expect(JSON.parse(response.body)["token"]).to be_nil
    expect(OtpCode.last.attempts).to eq(1)
  end

  it "brûle le code après cinq essais" do
    code = demander_code
    5.times { valider_code("000000") }

    valider_code(code)
    expect(response).to have_http_status(:unauthorized)
  end

  it "refuse un code expiré" do
    code = demander_code
    OtpCode.update_all(expires_at: 1.minute.ago)

    valider_code(code)
    expect(response).to have_http_status(:unauthorized)
  end

  it "demander un nouveau code périme le précédent" do
    ancien = demander_code
    nouveau = demander_code

    expect(nouveau).not_to eq(ancien)
    valider_code(ancien)
    expect(response).to have_http_status(:unauthorized)

    valider_code(nouveau)
    expect(response).to have_http_status(:ok)
  end

  it "plafonne les demandes de code" do
    3.times { demander_code }
    sms_envoyes.clear

    post "/api/v1/auth/login", params: { phone_number: manager.phone_number, password: "password123" }

    expect(response).to have_http_status(:too_many_requests)
    expect(sms_envoyes).to be_empty
    expect(OtpCode.count).to eq(3)
  end

  it "dit quand le SMS n'a pas pu partir, sans ouvrir de session" do
    allow(SmsSender).to receive(:deliver).and_return(false)

    post "/api/v1/auth/login", params: { phone_number: manager.phone_number, password: "password123" }

    expect(response).to have_http_status(:service_unavailable)
    expect(JSON.parse(response.body)["token"]).to be_nil
  end

  it "refuse un mauvais mot de passe sans envoyer de SMS" do
    post "/api/v1/auth/login", params: { phone_number: manager.phone_number, password: "faux" }

    expect(response).to have_http_status(:unauthorized)
    expect(SmsSender).not_to have_received(:deliver)
  end

  it "laisse les voyageurs se connecter sans code" do
    post "/api/v1/auth/login", params: { phone_number: passenger.phone_number, password: "password123" }

    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)["token"]).to be_present
    expect(sms_envoyes).to be_empty
  end

  it "garde la connexion simple du chef de gare tant que la passerelle SMS n'est pas configurée" do
    allow(Rails.configuration.x).to receive(:sms_url).and_return(nil)
    allow(Rails.configuration.x).to receive(:sms_key).and_return(nil)

    post "/api/v1/auth/login", params: { phone_number: manager.phone_number, password: "password123" }

    expect(response).to have_http_status(:ok)
    expect(JSON.parse(response.body)["token"]).to be_present
  end
end
