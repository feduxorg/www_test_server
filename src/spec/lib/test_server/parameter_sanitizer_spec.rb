require "rails_helper"

RSpec.describe TestServer::PermittedParams::ParameterSanitizer do
  def params(hash)
    ActionController::Parameters.new(hash)
  end

  it "permits nothing by default" do
    expect(described_class.new.use(params(count: "1")).to_h).to eq({})
  end

  describe TestServer::PermittedParams::StringParameterSanitizer do
    it "converts booleans, applies defaults and drops unknown keys" do
      result = described_class.new.use(params(base64: "on", evil: "x"), "count" => 1, "gzip" => false)

      expect(result.to_h).to eq("base64" => true, "count" => 1, "gzip" => false)
    end

    it "keeps explicit values over defaults" do
      expect(described_class.new.use(params(count: "7"), "count" => 1)[:count]).to eq "7"
    end
  end

  describe TestServer::PermittedParams::StreamingParameterSanitizer do
    it "permits wait, count, expires and encoders" do
      result = described_class.new.use(params(wait: "10", count: "2", expires: "5", gzip: "yes"))

      expect(result.to_h).to eq("wait" => "10", "count" => "2", "expires" => "5", "gzip" => true)
    end
  end

  describe TestServer::PermittedParams::GeneratorParameterSanitizer do
    it "permits generator fields" do
      result = described_class.new.use(params(url: "/x", count: "1", timeout: "100", repeat: "on"))

      expect(result.to_h).to eq("url" => "/x", "count" => "1", "timeout" => "100", "repeat" => true)
    end
  end

  describe TestServer::PermittedParams::UsersParameterSanitizer do
    it "permits user attributes" do
      result = described_class.new.use(params(user: { email: "a@b.c", password: "secret", admin: "1" }))

      expect(result[:user].to_h).to eq("email" => "a@b.c", "password" => "secret")
    end
  end

  describe TestServer::PermittedParams::ResolverParameterSanitizer do
    it "permits resolver forms" do
      result = described_class.new.use(params(test_server_dns_requests_host_name: { name: "example.org" }))

      expect(result[:test_server_dns_requests_host_name][:name]).to eq "example.org"
    end
  end

  describe TestServer::PermittedParams::WhoisParameterSanitizer do
    it "permits whois requests" do
      result = described_class.new.use(params(test_server_whois_request: { request: "example.org" }))

      expect(result[:test_server_whois_request][:request]).to eq "example.org"
    end
  end
end
