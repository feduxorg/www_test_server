require "active_support/core_ext/integer/time"

Rails.application.configure do
  config.enable_reloading = false
  config.eager_load = true
  config.consider_all_requests_local = false
  config.action_controller.perform_caching = true

  # Assets are fingerprinted, so they can be cached for a long time.
  config.public_file_server.headers = { "cache-control" => "public, max-age=#{1.year.to_i}" }

  # This server is used to test HTTP proxies, so plain HTTP must keep working.
  # Opt in to HTTPS-only behavior when running behind a TLS-terminating proxy.
  config.assume_ssl = ENV["ASSUME_SSL"] == "true"
  config.force_ssl  = ENV["FORCE_SSL"] == "true"

  config.log_level = ENV.fetch("LOG_LEVEL", "info")
  config.silence_healthcheck_path = "/up"
  config.active_support.report_deprecations = false

  config.i18n.fallbacks = true
  config.active_record.dump_schema_after_migration = false
  config.active_record.attributes_for_inspect = [:id]
end
