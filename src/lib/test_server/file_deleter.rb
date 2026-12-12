require "fileutils"

module TestServer
  # Removes the uploaded temp file once all other operations ran.
  class FileDeleter
    def use(file)
      FileUtils.rm(file.path)
    rescue StandardError => e
      Rails.logger.error "#{e.class}: #{e.message}"
    end
  end
end
