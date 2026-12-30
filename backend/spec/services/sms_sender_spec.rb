require "rails_helper"

RSpec.describe SmsSender do
  before do
    allow(Rails.configuration.x).to receive(:sms_url).and_return("https://sekoly.example")
    allow(Rails.configuration.x).to receive(:sms_key).and_return("cle-partenaire")
  end

  it "poste le SMS sur l'API partenaire de Sekoly avec la clé" do
    requete = nil
    reponse = instance_double(Net::HTTPResponse, code: "201")
    allow(Net::HTTP).to receive(:start) do |_hote, _port, **_opts, &bloc|
      http = instance_double(Net::HTTP)
      allow(http).to receive(:request) { |r| requete = r; reponse }
      bloc.call(http)
    end

    expect(described_class.deliver(to: "+261341234567", body: "Code 123456", key: "otp-1")).to be(true)

    expect(requete.uri.to_s).to eq("https://sekoly.example/api/v1/partner/sms")
    expect(requete["X-Partner-Key"]).to eq("cle-partenaire")
    expect(JSON.parse(requete.body)).to eq("to" => "+261341234567", "body" => "Code 123456", "key" => "otp-1")
  end

  it "échoue proprement quand Sekoly refuse ou ne répond pas" do
    allow(Net::HTTP).to receive(:start).and_return(instance_double(Net::HTTPResponse, code: "503"))
    expect(described_class.deliver(to: "+261341234567", body: "Code 123456", key: "otp-1")).to be(false)

    allow(Net::HTTP).to receive(:start).and_raise(Net::OpenTimeout)
    expect(described_class.deliver(to: "+261341234567", body: "Code 123456", key: "otp-1")).to be(false)
  end

  it "reste fermé sans URL ou sans clé" do
    allow(Rails.configuration.x).to receive(:sms_key).and_return(nil)
    expect(described_class.configured?).to be(false)
    expect(described_class.deliver(to: "+261341234567", body: "x", key: "k")).to be(false)
  end
end
