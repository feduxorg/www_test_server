require "rails_helper"

RSpec.describe "/test_server/file_downloads" do
  let(:user) { create_user(:user) }

  def upload_params(label: "my-label", content: "payload\n")
    { test_server_file_download: { label: label, file: Rack::Test::UploadedFile.new(StringIO.new(content), "text/plain", original_filename: "payload.txt") } }
  end

  before do
    # No clamd in the test environment
    allow_any_instance_of(TestServer::VirusDetector).to receive(:use) { |_, file| file.virus_id = "No virus found" }
  end

  describe "as guest" do
    it "lists and shows files" do
      download = create_file_download(label: "public-file")

      get "/test_server/file_downloads"
      expect(response.body).to include "public-file"

      get "/test_server/file_downloads/#{download.id}"
      expect(response).to have_http_status :ok
    end

    it "requires login to upload" do
      get "/test_server/file_downloads/new"

      expect(response).to redirect_to "/users/sign_in"
    end
  end

  describe "GET /test_server/file_downloads/by-label/:label" do
    it "sends the file as attachment with length and type" do
      create_file_download(label: "v1.2.3", content: "a" * 100, filename: "data.bin", content_type: "application/x-test")

      get "/test_server/file_downloads/by-label/v1.2.3"

      expect(response).to have_http_status :ok
      expect(response.body).to eq "a" * 100
      expect(response.media_type).to eq "application/x-test"
      expect(response.headers["Content-Disposition"]).to start_with 'attachment; filename="data.bin"'
      expect(response.headers["Content-Length"]).to eq "100"
    end

    it "returns 404 for unknown labels" do
      get "/test_server/file_downloads/by-label/nope"

      expect(response).to have_http_status :not_found
    end
  end

  describe "as user" do
    before { sign_in user }

    it "uploads a file and records type, checksum and scan result" do
      post "/test_server/file_downloads", params: upload_params

      download = TestServer::FileDownload.last
      expect(response).to redirect_to "/test_server/file_downloads/#{download.id}"
      expect(download.user).to eq user
      expect(download.filetype).to eq "ASCII text"
      expect(download.checksum).to eq "SHA256 #{Digest::SHA256.hexdigest("payload\n")}"
      expect(download.virus_id).to eq "No virus found"
      expect(download.file.download).to eq "payload\n"
    end

    it "re-renders the form with 422 on invalid input" do
      post "/test_server/file_downloads", params: { test_server_file_download: { label: "" } }

      expect(response).to have_http_status :unprocessable_content
    end

    it "updates the label and the file" do
      download = create_file_download(label: "old")

      patch "/test_server/file_downloads/#{download.id}", params: upload_params(label: "new", content: "v2")

      expect(download.reload.label).to eq "new"
      expect(download.file.download).to eq "v2"
      expect(response).to have_http_status :see_other
    end

    it "updates only the label" do
      download = create_file_download(label: "old")

      patch "/test_server/file_downloads/#{download.id}", params: { test_server_file_download: { label: "renamed" } }

      expect(download.reload.label).to eq "renamed"
    end

    it "rejects a duplicate label on update" do
      create_file_download(label: "taken")
      download = create_file_download(label: "mine")

      patch "/test_server/file_downloads/#{download.id}", params: { test_server_file_download: { label: "taken" } }

      expect(response).to have_http_status :unprocessable_content
    end

    it "deletes a file" do
      download = create_file_download

      delete "/test_server/file_downloads/#{download.id}"

      expect(response).to redirect_to "/test_server/file_downloads"
      expect(TestServer::FileDownload.exists?(download.id)).to be false
    end

    it "renders new and edit forms" do
      get "/test_server/file_downloads/new"
      expect(response).to have_http_status :ok

      get "/test_server/file_downloads/#{create_file_download.id}/edit"
      expect(response).to have_http_status :ok
    end
  end

  it "denies uploads for signed in guests" do
    sign_in create_user(:guest)

    get "/test_server/file_downloads/new"

    expect(response).to redirect_to "/"
    expect(flash[:alert]).to eq "You are not authorized to perform this action."
  end
end
