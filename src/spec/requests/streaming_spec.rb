require "rails_helper"

RSpec.describe "/test_server/streaming/*" do
  it "streams numbered chunks" do
    get "/test_server/streaming/plain", params: { count: 3, wait: 0 }

    expect(response).to have_http_status :ok
    expect(response.body).to eq "1: data2: data3: data"
    expect(cache_control).to include "no-cache"
  end

  it "streams base64 encoded chunks" do
    get "/test_server/streaming/plain", params: { count: 1, wait: 0, base64_strict: "on" }

    expect(Base64.strict_decode64(response.body)).to eq "1: data"
  end

  it "streams random characters" do
    get "/test_server/streaming/random", params: { count: 4, wait: 0 }

    expect(response.body.force_encoding("UTF-8").chars.size).to eq 4
  end

  it "streams the EICAR signature character by character" do
    get "/test_server/streaming/eicar", params: { count: 2, wait: 0 }

    expect(response.body).to eq UploadHelpers::EICAR * 2
  end

  it "waits `wait` milliseconds between chunks" do
    started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
    get "/test_server/streaming/plain", params: { count: 3, wait: 50 }
    elapsed = Process.clock_gettime(Process::CLOCK_MONOTONIC) - started

    expect(elapsed).to be >= 0.15
  end

  it "lists the endpoints" do
    get "/test_server/streaming"

    expect(response.body).to include "/test_server/streaming/eicar"
  end
end
