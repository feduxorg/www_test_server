require "rails_helper"

RSpec.describe "TestServer file operations" do
  let(:file) { TestServer::UploadedFile.new(uploaded_file("hello world\n", filename: "../hello.txt")) }

  describe TestServer::VirusDetector do
    it "reports a missing scanner" do
      described_class.new(command: nil).use(file)

      expect(file.virus_id).to include 'Scan commands "clamdscan" and "clamscan" not found'
      expect(file.virus_id).to include "hello.txt"
    end

    it "streams the file to clamd and reports a clean file" do
      log = Tempfile.new("args")
      command = fake_command(%(echo "$@" > #{log.path}; echo "$4: OK"; exit 0))

      described_class.new(command: command).use(file)

      expect(file.virus_id).to eq "No virus found"
      expect(File.read(log.path)).to start_with "--stream --no-summary #{file.path}"
    end

    it "extracts the virus name when clamdscan exits with 1" do
      command = fake_command(%(echo "stream: Eicar-Signature FOUND"; exit 1))

      described_class.new(command: command).use(file)

      expect(file.virus_id).to eq "Eicar-Signature"
      expect(file).to be_contains_virus
    end

    it "reports scanner errors from stdout and stderr" do
      described_class.new(command: fake_command(%(echo "ERROR: Could not connect to clamd"; exit 2))).use(file)
      expect(file.virus_id).to eq "Scan failed due to error: Could not connect to clamd"

      described_class.new(command: fake_command(%(echo "ERROR: Broken pipe" >&2; exit 2))).use(file)
      expect(file.virus_id).to eq "Scan failed due to error: Broken pipe"
    end

    it "reports a timeout" do
      described_class.new(command: fake_command("sleep 5"), timeout: 0.2).use(file)

      expect(file.virus_id).to eq 'Timeout "0.2" reached before finishing scan.'
    end
  end

  describe TestServer::FiletypeDetector do
    it "describes the file using libmagic via file(1)" do
      described_class.new.use(file)

      expect(file.filetype).to eq "ASCII text"
      expect(file).to have_filetype
    end

    it "reports an error when file(1) is missing" do
      described_class.new(command: nil).use(file)

      expect(file.filetype).to eq 'An error occured while determine file type for "hello.txt".'
    end

    it "reports an error when file(1) fails" do
      described_class.new(command: fake_command("echo boom >&2; exit 1")).use(file)

      expect(file.filetype).to start_with "An error occured"
    end
  end

  describe "checksum calculators" do
    it "adds SHA256 and MD5 checksums" do
      TestServer::Sha256Calculator.new.use(file)
      TestServer::MD5Calculator.new.use(file)

      expect(file.checksum.map(&:to_s)).to eq [
        "SHA256 #{Digest::SHA256.hexdigest("hello world\n")}",
        "MD5 #{Digest::MD5.hexdigest("hello world\n")}"
      ]
      expect(file.checksum.map(&:algorithm)).to eq %i[sha256 md5]
      expect(file).to have_checksum
    end

    it "records a failure instead of raising" do
      missing = TestServer::UploadedFile.new(nil)

      TestServer::Sha256Calculator.new.use(missing)

      expect(missing.checksum.first.to_s).to start_with "An error occured while determine checksum"
    end

    it "surfaces a missing compute_checksum implementation as a programming error" do
      expect { TestServer::ChecksumCalculator.new.use(file) }.to raise_error NotImplementedError
    end
  end

  describe TestServer::FilePermissionsRelaxer do
    it "makes the file world readable and writable" do
      described_class.new.use(file)

      expect(File.stat(file.path).mode & 0o777).to eq 0o666
    end

    it "swallows errors" do
      expect { described_class.new.use(TestServer::UploadedFile.new(nil)) }.not_to raise_error
    end
  end

  describe TestServer::FileDeleter do
    it "deletes the file" do
      path = file.path
      described_class.new.use(file)

      expect(File).not_to exist(path)
    end

    it "swallows errors" do
      expect { described_class.new.use(TestServer::UploadedFile.new(nil)) }.not_to raise_error
    end
  end
end
