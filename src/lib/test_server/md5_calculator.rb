require "digest"

module TestServer
  class MD5Calculator < ChecksumCalculator
    private

    def compute_checksum(file)
      Checksum.new(algorithm: :md5, prefix: "MD5", engine: Digest::MD5, data: File.binread(file.path))
    end
  end
end
