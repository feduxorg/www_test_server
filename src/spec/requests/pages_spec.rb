require "rails_helper"

RSpec.describe "Public pages" do
  %w[/ /dashboard /static /test_server/active_content /test_server/active_content/javascript
     /test_server/file_uploader /test_server/file_uploader/upload /test_server/file_downloads
     /users/sign_in].each do |path|
    it "GET #{path} renders" do
      get path

      expect(response).to have_http_status :ok
      expect(response.media_type).to eq "text/html"
    end
  end

  it "serves static files" do
    get "/static/plain.html"

    expect(response).to have_http_status :ok
  end

  it "answers the health check" do
    get "/up"

    expect(response).to have_http_status :ok
  end

  it "keeps the inline JavaScript of the active content page (no CSP)" do
    get "/test_server/active_content/javascript"

    expect(response.body).to include 'alert("Hello World")'
    expect(response.headers).not_to have_key "Content-Security-Policy"
  end

  it "shows the version and a login link" do
    get "/"

    expect(response.body).to include "v#{TestServer::VERSION}", "/users/sign_in"
  end

  it "hides member-only navigation from guests" do
    get "/"

    expect(response.body).not_to include "/test_server/generator/xhr"
    expect(response.body).not_to include "/test_server/whois_requests/new"
  end

  it "shows member navigation to signed in users" do
    sign_in create_user(:user)
    get "/"

    expect(response.body).to include "/test_server/generator/xhr", "/test_server/whois_requests/new",
                                     "/test_server/file_downloads/new"
  end

  describe "errors", :production_errors do
    it "renders 404 inside the layout" do
      get "/does-not-exist"

      expect(response).to have_http_status :not_found
      expect(response.body).to include "Not Found", "ts-warning-box"
    end

    it "answers non-HTML errors without a body" do
      get "/does-not-exist.json"

      expect(response).to have_http_status :not_found
      expect(response.body).to be_empty
    end

    it "renders 400 for an upload without a file" do
      post "/test_server/file_uploader/upload", params: { test_server_file_upload: { virus_scan: "1" } }

      expect(response).to have_http_status :bad_request
      expect(response.body).to include "No or empty file uploaded"
    end
  end
end
