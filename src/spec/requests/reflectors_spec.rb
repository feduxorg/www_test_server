require "rails_helper"

RSpec.describe "/test_server/reflectors/*" do
  it "reflects request headers" do
    get "/test_server/reflectors/request_headers", headers: { "X-Proxy-Test" => "hello", "Via" => "1.1 squid" }

    expect(response).to have_http_status :ok
    expect(response.body).to include "X-Proxy-Test", "hello", "Via", "1.1 squid"
  end

  it "reflects the client IP address, honoring X-Forwarded-For from trusted proxies" do
    get "/test_server/reflectors/client_ip_address", headers: { "REMOTE_ADDR" => "10.0.0.1", "X-Forwarded-For" => "203.0.113.7" }

    expect(response.body).to include "203.0.113.7"
  end

  it "reflects query parameters" do
    get "/test_server/reflectors/params", params: { foo: "bar", empty: "" }

    expect(response.body).to include "foo", "bar", "empty", "&lt;no value&gt;"
    expect(response.body).not_to include ">controller<"
  end

  it "echoes the POSTed request body without CSRF token" do
    post "/test_server/reflectors/request_body", params: "field_name1=field_value1&x=%C3%A4",
                                                headers: { "Content-Type" => "application/x-www-form-urlencoded" }

    expect(response).to have_http_status :ok
    expect(response.body).to eq "field_name1=field_value1&x=%C3%A4"
  end

  it "explains how to POST a request body" do
    get "/test_server/reflectors/request_body"

    expect(response.body).to include "curl -X POST", "http://www.example.com/test_server/reflectors/request_body"
  end

  it "lists the reflectors" do
    get "/test_server/reflectors"

    expect(response).to have_http_status :ok
  end
end
