require "rails_helper"

RSpec.describe "Form models" do
  describe TestServer::FileUpload do
    it "parses checkbox values" do
      upload = described_class.new(virus_scan: "1", checksum_calculation: "on", filetype_detection: "0")

      expect(upload.virus_scan).to be true
      expect(upload.checksum_calculation).to be true
      expect(upload.filetype_detection).to be false
      expect(upload).not_to be_persisted
    end

    it "wraps the uploaded file" do
      upload = described_class.new(uploaded_file: uploaded_file("x", filename: "x.txt"))

      expect(upload.uploaded_file.name).to eq "x.txt"
      expect(described_class.new.uploaded_file).to be_blank
    end
  end

  describe TestServer::DnsRequests::HostName do
    it "validates host names" do
      expect(described_class.new(name: "www.example.org")).to be_valid
      expect(described_class.new(name: "bad host!")).not_to be_valid
      expect(described_class.new(name: "")).not_to be_valid
    end
  end

  describe TestServer::DnsRequests::IpAddress do
    it "validates IPv4 and IPv6 addresses" do
      expect(described_class.new(ip_address: "192.0.2.1")).to be_valid
      expect(described_class.new(ip_address: "2001:db8::1")).to be_valid
      expect(described_class.new(ip_address: "999.1.1.1")).not_to be_valid
    end
  end

  describe TestServer::Reflectors::RequestHeader do
    it "turns rack header names into HTTP header names" do
      expect(described_class.new(name: "HTTP_X_FORWARDED_FOR", value: "1.2.3.4").name).to eq "X-Forwarded-For"
    end
  end

  describe TestServer::Reflectors::Parameter do
    it "shows a placeholder for blank values" do
      expect(described_class.new(name: "a", value: "").value).to eq "<no value>"
    end
  end

  describe TestServer::WhoisRequest do
    it "requires a request" do
      expect(described_class.new(request: "example.org")).to be_valid
      expect(described_class.new).not_to be_valid
    end
  end
end
