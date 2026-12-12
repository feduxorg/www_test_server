require "rails_helper"

RSpec.describe "/test_server/file_uploader/upload" do
  def upload(content, **options)
    post "/test_server/file_uploader/upload", params: {
      test_server_file_upload: { uploaded_file: Rack::Test::UploadedFile.new(StringIO.new(content), "text/plain", original_filename: "<script>evil.txt") }.merge(options)
    }
  end

  it "shows name and size of the upload" do
    upload("hello world\n")

    expect(response).to have_http_status :ok
    expect(response.body).to include "&lt;script&gt;evil.txt", "12 B"
    expect(response.body).not_to include "<script>evil"
  end

  it "computes checksums and file type on request" do
    upload("hello world\n", checksum_calculation: "1", filetype_detection: "1")

    expect(response.body).to include "SHA256 #{Digest::SHA256.hexdigest("hello world\n")}",
                                     "MD5 #{Digest::MD5.hexdigest("hello world\n")}",
                                     "ASCII text"
  end

  it "runs the virus scan on request" do
    allow_any_instance_of(TestServer::VirusDetector).to receive(:use) { |_, file| file.virus_id = "Eicar-Signature" }

    upload(UploadHelpers::EICAR, virus_scan: "1")

    expect(response.body).to include "Eicar-Signature"
  end

  it "deletes the temp file afterwards" do
    paths = []
    allow_any_instance_of(TestServer::FileDeleter).to receive(:use).and_wrap_original do |original, file|
      paths << file.path
      original.call(file)
    end

    upload("x")

    expect(paths.size).to eq 1
    expect(File).not_to exist(paths.first)
  end
end
