require "rails_helper"

RSpec.describe "/test_server/string/*" do
  describe "GET /test_server/string/plain" do
    it "returns plain text" do
      get "/test_server/string/plain"

      expect(response).to have_http_status :ok
      expect(response.media_type).to eq "text/plain"
      expect(response.body).to eq "Plain Data\n"
    end

    it "repeats the data count times" do
      get "/test_server/string/plain", params: { count: 10 }

      expect(response.body.lines.size).to eq 10
    end

    it "prevents caching by default" do
      get "/test_server/string/plain"

      expect(cache_control).to include "no-cache"
    end

    it "allows caching with ?expires=" do
      get "/test_server/string/plain", params: { expires: 500 }

      expect(cache_control).to include "max-age=500", "public", "must-revalidate"
    end

    it "supports base64, base64_strict and gzip encoding" do
      get "/test_server/string/plain", params: { base64: "on" }
      expect(Base64.decode64(response.body)).to eq "Plain Data\n"

      get "/test_server/string/plain", params: { base64_strict: "on" }
      expect(Base64.strict_decode64(response.body)).to eq "Plain Data\n"

      get "/test_server/string/plain", params: { gzip: "yes" }
      expect(Zlib::Inflate.inflate(response.body)).to eq "Plain Data\n"
    end

    it "compresses the response when the client accepts gzip (Rack::Deflater)" do
      get "/test_server/string/plain", params: { count: 100 }, headers: { "Accept-Encoding" => "gzip" }

      expect(response.headers["Content-Encoding"]).to eq "gzip"
    end
  end

  describe "GET /test_server/string/random" do
    it "returns count random characters" do
      get "/test_server/string/random", params: { count: 2 }

      expect(response).to have_http_status :ok
      expect(response.body.force_encoding("UTF-8").chars.size).to eq 2
    end
  end

  describe "GET /test_server/string/sleep" do
    it "answers with plain data after waiting `wait` milliseconds" do
      allow(Kernel).to receive(:sleep)

      get "/test_server/string/sleep", params: { wait: 2_500, count: 2 }

      expect(Kernel).to have_received(:sleep).with(2.5)
      expect(response.body).to eq "Plain Data\n" * 2
    end

    it "waits 1000 ms by default and caps the wait at 300 s" do
      allow(Kernel).to receive(:sleep)

      get "/test_server/string/sleep"
      get "/test_server/string/sleep", params: { wait: 900_000 }

      expect(Kernel).to have_received(:sleep).with(1.0).ordered
      expect(Kernel).to have_received(:sleep).with(300.0).ordered
    end
  end

  describe "GET /test_server/string/eicar" do
    it "serves the EICAR test signature" do
      get "/test_server/string/eicar"

      expect(response.body).to eq UploadHelpers::EICAR
    end
  end

  describe "GET /test_server/string" do
    it "lists the endpoints" do
      get "/test_server/string"

      expect(response).to have_http_status :ok
      expect(response.body).to include "/test_server/string/plain", "/test_server/string/sleep"
    end
  end
end
