module TestServer
  # Base class for checksum operations. Subclasses implement #compute_checksum.
  class ChecksumCalculator
    def use(file)
      file.checksum = compute_checksum(file)
    rescue StandardError => e
      Rails.logger.error "#{e.class}: #{e.message}"
      file.checksum = FailedChecksum.new("An error occured while determine checksum for \"#{file.name}\".")
    end

    private

    def compute_checksum(_file)
      raise NotImplementedError, "#{self.class} must implement #compute_checksum"
    end
  end
end
