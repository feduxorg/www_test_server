require_relative "boot"

require "rails"
require "active_model/railtie"
require "active_job/railtie"
require "active_record/railtie"
require "active_storage/engine"
require "action_controller/railtie"
require "action_mailer/railtie"
require "action_view/railtie"

# Require the gems listed in Gemfile, including any gems
# you've limited to :test, :development, or :production.
Bundler.require(*Rails.groups)

require_relative "../lib/custom_logger_formatter"
require_relative "../lib/app_config"

# The application module is deliberately NOT named `TestServer`: that name is
# the domain namespace (models, controllers, lib) managed by Zeitwerk.
module WwwTestServer
  class Application < Rails::Application
    config.load_defaults 8.1

    # lib/test_server/** is autoloaded (namespace TestServer::*).
    config.autoload_lib(ignore: %w[assets tasks custom_logger_formatter.rb app_config.rb])

    config.generators.system_tests = nil

    # Render all exceptions through our own controller (keeps the app layout
    # and returns the correct status code to proxies).
    config.exceptions_app = ->(env) { TestServer::ErrorsController.action(:show).call(env) }

    # HTTP caching store
    config.cache_store = :memory_store

    # Compress responses when the client asks for it (proxy tests rely on it)
    config.middleware.use Rack::Deflater

    # DNS servers used by the DNS lookup pages
    config.x.name_servers = ENV["TEST_SERVER_NAME_SERVERS"].to_s.split(/ /)

    config.action_mailer.default_url_options = AppConfig.action_mailer_default_url
    config.secret_key_base = AppConfig.secret_key_base(root: File.expand_path("..", __dir__))

    # Active Storage: local disk service, location configurable for Docker volumes
    config.active_storage.service = :local
    config.active_storage.variant_processor = :disabled

    # Single logger for everything, tagged per request
    logger = ActiveSupport::Logger.new($stdout)
    logger.formatter = CustomLoggerFormatter.new
    config.logger = ActiveSupport::TaggedLogging.new(logger)
    config.log_tags = [:request_id, :remote_ip, :host]
    config.log_level = ENV.fetch("LOG_LEVEL", "info")
  end
end
