require_relative "boot"

require "rails/all"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

module Backend
  class Application < Rails::Application
    # Initialize configuration defaults for originally generated Rails version.
    config.load_defaults 8.0

    # Please, add to the `ignore` list any other `lib` subdirectories that do
    # not contain `.rb` files, or that should not be reloaded or eager loaded.
    # Common ones are `templates`, `generators`, or `middleware`, for example.
    config.autoload_lib(ignore: %w[assets tasks])

    # Configuration for the application, engines, and railties goes here.
    #
    # These settings can be overridden in specific environments using the files
    # in config/environments, which are processed later.
    #
    # Les horaires affichés sont ceux de la gare, pas ceux du serveur.
    config.time_zone = "Indian/Antananarivo"
    # config.eager_load_paths << Rails.root.join("extras")

    # Only loads a smaller set of middleware suitable for API only apps.
    # Middleware like session, flash, cookies can be added back manually.
    # Skip views, helpers and assets when generating a new resource.
    config.api_only = true

    # Internationalisation : français (défaut) et malagasy
    config.i18n.available_locales = %i[fr mg]
    config.i18n.default_locale = :fr
    config.i18n.fallbacks = [ :fr ]

    # Tant que l'application ne sert qu'aux guichets, le public ne peut ni créer
    # de compte ni réserver. OUVERT_AU_PUBLIC=true pour l'ouvrir.
    config.x.ouvert_au_public = ENV["OUVERT_AU_PUBLIC"] == "true"

    # La connexion de démonstration ouvre un compte sans mot de passe, chef de
    # gare compris : elle n'existe qu'en local. Aucun ENV ne la rouvre — une
    # ligne dans le .env du serveur ne doit pas pouvoir désactiver
    # l'authentification en production.
    config.x.demo_login = Rails.env.local?

    # Passerelle SMS : les codes partent par le téléphone collecteur de Sekoly
    # (voir deploy/README.md). Sans URL ni clé, la connexion à deux facteurs
    # du chef de gare reste inactive.
    config.x.sms_url = ENV["SEKOLY_SMS_URL"]
    config.x.sms_key = ENV["SEKOLY_SMS_KEY"]
  end
end
