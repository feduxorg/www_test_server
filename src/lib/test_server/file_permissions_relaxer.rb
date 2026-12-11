require "fileutils"

module TestServer
  # Makes the temp file world readable so a local clamd running as another
  # user can read it.
  class FilePermissionsRelaxer
    def use(file)
      FileUtils.chmod 0o666, file.path
    rescue StandardError => e
      Rails.logger.error "#{e.class}: #{e.message}"
    end
  end
end
