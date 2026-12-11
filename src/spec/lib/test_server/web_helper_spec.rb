require "rails_helper"

RSpec.describe TestServer::WebHelper do
  subject(:helper) { Class.new { include TestServer::WebHelper }.new }

  describe "#generate_string" do
    it "repeats the line count times" do
      expect(helper.generate_string("3")).to eq "Plain Data\n" * 3
    end
  end

  describe "#generate_random_string" do
    it "returns count characters" do
      expect(helper.generate_random_string(25).chars.size).to eq 25
    end
  end

  describe "#generate_eicar" do
    it "returns the EICAR test signature" do
      expect(helper.generate_eicar.join).to eq UploadHelpers::EICAR
    end
  end

  describe "#encode" do
    it "returns the data unchanged without encoders" do
      expect(helper.encode({}) { "data" }).to eq "data"
    end

    it "applies base64" do
      expect(helper.encode(base64: true) { "data" }).to eq Base64.encode64("data")
    end

    it "applies gzip after base64_strict when both are enabled" do
      result = helper.encode(base64_strict: true, gzip: true) { "data" }

      expect(Base64.strict_decode64(Zlib::Inflate.inflate(result))).to eq "data"
    end

    it "ignores disabled and unknown keys" do
      expect(helper.encode(base64: false, count: 3) { "data" }).to eq "data"
    end
  end
end

RSpec.describe "String#to_bool" do
  it "maps truthy and falsy words" do
    expect(%w[true t yes y on ON].map(&:to_bool)).to all(be true)
    expect(["false", "f", "no", "n", "off", ""].map(&:to_bool)).to all(be false)
    expect("10".to_bool).to eq "10"
    expect(5.to_bool).to eq 5
  end
end
