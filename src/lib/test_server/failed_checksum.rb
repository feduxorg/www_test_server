module TestServer
  # Stands in for a Checksum when calculating it failed.
  FailedChecksum = Data.define(:value) do
    def to_s = value
  end
end
