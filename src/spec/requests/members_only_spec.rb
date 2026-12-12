require "rails_helper"

RSpec.describe "Member-only tools" do
  %w[/test_server/generator /test_server/generator/xhr /test_server/meta_information
     /test_server/whois_requests/new /test_server/dns_requests/host_name/new
     /test_server/dns_requests/ip_address/new].each do |path|
    it "GET #{path} requires login" do
      get path

      expect(response).to redirect_to "/users/sign_in"
    end

    it "GET #{path} renders for users" do
      sign_in create_user(:user)
      get path

      expect(response).to have_http_status :ok
    end
  end

  describe "with a signed in user" do
    before { sign_in create_user(:user) }

    it "prefills the XHR generator from query parameters" do
      get "/test_server/generator/xhr", params: { url: "/test_server/string/plain", count: 3, timeout: 50, repeat: "on" }

      expect(response.body).to include 'value="/test_server/string/plain"', 'value="3"', 'value="50"', "checked"
      expect(response.body).to include "http://www.example.com/test_server/streaming/eicar"
    end

    it "resolves host names" do
      resolver = instance_double(Resolv::DNS, getaddresses: %w[192.0.2.10 2001:db8::10])
      allow(Resolv::DNS).to receive(:new).and_return(resolver)
      allow(Rails.configuration.x).to receive(:name_servers).and_return(["192.0.2.53"])

      post "/test_server/dns_requests/host_name", params: { test_server_dns_requests_host_name: { name: " example.org " } }

      expect(response.body).to include "example.org", "192.0.2.10", "2001:db8::10"
      expect(resolver).to have_received(:getaddresses).with("example.org")
    end

    it "resolves IP addresses" do
      allow(Resolv).to receive(:getnames).with("192.0.2.10").and_return(["host.example.org"])

      post "/test_server/dns_requests/ip_address", params: { test_server_dns_requests_ip_address: { ip_address: "192.0.2.10" } }

      expect(response.body).to include "host.example.org"
    end

    it "reports failed DNS lookups" do
      allow(Resolv).to receive(:getaddresses).and_raise(Resolv::ResolvError, "boom")

      post "/test_server/dns_requests/host_name", params: { test_server_dns_requests_host_name: { name: "nope.invalid" } }

      expect(response.body).to include "N/A", "Resolving &quot;nope.invalid&quot; failed"
    end

    it "runs whois lookups" do
      client = instance_double(Whois::Client, lookup: "Domain Name: EXAMPLE.ORG")
      allow(Whois::Client).to receive(:new).and_return(client)

      post "/test_server/whois_requests", params: { test_server_whois_request: { request: "example.org" } }

      expect(response.body).to include "Domain Name: EXAMPLE.ORG"
    end

    it "reports failed whois lookups" do
      allow(Whois::Client).to receive(:new).and_raise(Timeout::Error, "slow")

      post "/test_server/whois_requests", params: { test_server_whois_request: { request: "example.org" } }

      expect(response.body).to include "N/A"
    end
  end
end
