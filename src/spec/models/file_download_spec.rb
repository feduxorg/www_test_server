require "rails_helper"

RSpec.describe TestServer::FileDownload do
  it "stores the file with Active Storage" do
    download = create_file_download(content: "a" * 1024, filename: "a.bin", content_type: "application/x-test")

    expect(download.name).to eq "a.bin"
    expect(download.mime_type).to eq "application/x-test"
    expect(download.size).to eq "1024 B, 1.00 KiB, 0.00 MiB, 0.00 GiB"
    expect(download.file.download).to eq "a" * 1024
  end

  it "requires a file and a unique label" do
    create_file_download(label: "taken")

    expect(described_class.new(label: "x")).not_to be_valid
    duplicate = described_class.new(label: "taken", file: { io: StringIO.new("x"), filename: "x" })
    expect(duplicate).not_to be_valid
    expect(duplicate.errors[:label]).to be_present
  end

  it "has safe defaults without an attachment" do
    download = described_class.new

    expect(download.name).to eq ""
    expect(download.mime_type).to eq "application/octet-stream"
    expect(download.size).to start_with "0 B"
  end
end

RSpec.describe Role do
  it "requires unique names" do
    described_class.create!(name: "admin")

    expect(described_class.new(name: "admin")).not_to be_valid
  end
end
