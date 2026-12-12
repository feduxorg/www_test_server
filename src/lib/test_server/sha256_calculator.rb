require "digest"

module TestServer
  class Sha256Calculator < ChecksumCalculator
    private

    def compute_checksum(file)
      Checksum.new(algorithm: :sha256, prefix: "SHA256", engine: Digest::SHA256, data: File.binread(file.path))
    end
  end
end
