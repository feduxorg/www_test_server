require "securerandom"
require "addressable/uri"
require "fileutils"

# Boot-time configuration derived from environment variables.
#
# Lives outside the autoloaded TestServer namespace because
# config/application.rb needs it before Zeitwerk is set up.
module AppConfig
  class << self
    def action_mailer_default_url(env = ENV)
      url = env["ACTION_MAILER_DEFAULT_URL"]
      return { host: "localhost", port: 3000 } if url.blank?

      uri = Addressable::URI.heuristic_parse(url.to_s)
      { host: uri.host, port: uri.port }.compact
    end

    # SECRET_KEY_BASE (or legacy RAILS_SECRET_KEY_BASE) wins. Otherwise a
    # key is generated once and persisted, so sessions survive restarts and
    # are shared between Puma workers.
    def secret_key_base(root:, env: ENV)
      key = env["SECRET_KEY_BASE"].presence || env["RAILS_SECRET_KEY_BASE"].presence
      return key if key
      # Image builds (assets:precompile) must not bake a key into the image.
      return SecureRandom.hex(64) if env["SECRET_KEY_BASE_DUMMY"].present?

      dir = env["STORAGE_PATH"].presence || File.join(root.to_s, "storage")
      file = File.join(dir, "secret_key_base")
      return File.read(file).strip if File.exist?(file)

      SecureRandom.hex(64).tap do |generated|
        FileUtils.mkdir_p(dir)
        File.write(file, generated, perm: 0o600)
      end
    rescue SystemCallError
      SecureRandom.hex(64)
    end
  end
end
