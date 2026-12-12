require "rails_helper"

RSpec.describe TestServer::UploadedFile do
  it "exposes name, path and sizes of the upload" do
    file = described_class.new(uploaded_file("a" * 2048, filename: "dir/a.bin"))

    expect(file.name).to eq "a.bin"
    expect(File).to exist(file.path)
    expect(file.raw_size).to eq 2048
    expect(file.size.transform_values(&:to_s)).to eq(
      b: "2048 B", kib: "2.00 KiB", mib: "0.00 MiB", gib: "0.00 GiB"
    )
    expect(file).not_to be_blank
  end

  it "treats a missing upload as blank" do
    file = described_class.new(nil)

    expect(file).to be_blank
    expect(file.name).to eq ""
    expect(file.path).to eq ""
    expect(file).not_to have_filetype
    expect(file).not_to be_contains_virus
    expect(file).not_to have_checksum
  end
end

RSpec.describe TestServer::FileSize do
  it "formats bytes in all units" do
    expect(described_class.new(3 * 1024 * 1024).to_s).to eq "3145728 B, 3072.00 KiB, 3.00 MiB, 0.00 GiB"
  end
end
