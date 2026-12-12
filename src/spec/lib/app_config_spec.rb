require "rails_helper"

RSpec.describe AppConfig do
  describe ".action_mailer_default_url" do
    it "defaults to localhost:3000" do
      expect(described_class.action_mailer_default_url({})).to eq(host: "localhost", port: 3000)
    end

    it "parses ACTION_MAILER_DEFAULT_URL" do
      env = { "ACTION_MAILER_DEFAULT_URL" => "https://test.example.com:8443/x" }

      expect(described_class.action_mailer_default_url(env)).to eq(host: "test.example.com", port: 8443)
    end
  end

  describe ".secret_key_base" do
    it "prefers SECRET_KEY_BASE, then RAILS_SECRET_KEY_BASE" do
      expect(described_class.secret_key_base(root: "/x", env: { "SECRET_KEY_BASE" => "a", "RAILS_SECRET_KEY_BASE" => "b" })).to eq "a"
      expect(described_class.secret_key_base(root: "/x", env: { "RAILS_SECRET_KEY_BASE" => "b" })).to eq "b"
    end

    it "generates a key once and persists it in STORAGE_PATH" do
      Dir.mktmpdir do |dir|
        env = { "STORAGE_PATH" => dir }
        first = described_class.secret_key_base(root: "/x", env: env)

        expect(first.size).to eq 128
        expect(described_class.secret_key_base(root: "/x", env: env)).to eq first
        expect(File.stat(File.join(dir, "secret_key_base")).mode & 0o777).to eq 0o600
      end
    end

    it "persists nothing during image builds (SECRET_KEY_BASE_DUMMY)" do
      Dir.mktmpdir do |dir|
        env = { "STORAGE_PATH" => dir, "SECRET_KEY_BASE_DUMMY" => "1" }

        expect(described_class.secret_key_base(root: "/x", env: env).size).to eq 128
        expect(Dir.children(dir)).to be_empty
      end
    end

    it "falls back to a random key when the storage is not writable" do
      key = described_class.secret_key_base(root: "/proc/does-not-exist", env: {})

      expect(key.size).to eq 128
    end
  end
end
