require "rails_helper"

RSpec.describe "TestServer encoders" do
  let(:input) { "Plain Data\n" * 3 }

  {
    TestServer::Encoders::Null => ->(s) { s },
    TestServer::Encoders::Base64 => ->(s) { Base64.encode64(s) },
    TestServer::Encoders::Base64Strict => ->(s) { Base64.strict_encode64(s) },
    TestServer::Encoders::Gzip => ->(s) { Zlib::Deflate.deflate(s) }
  }.each do |klass, reference|
    describe klass do
      subject(:encoder) { klass.new }

      it "encodes like the reference implementation" do
        expect(encoder.encode(input)).to eq reference.call(input)
      end

      it "round-trips" do
        expect(encoder.decode(encoder.encode(input))).to eq input
      end
    end
  end

  describe TestServer::Encoder do
    it "derives its name from the class" do
      expect(TestServer::Encoders::Base64Strict.new.name).to eq :base64_strict
    end

    it "compares and hashes by name" do
      a = TestServer::Encoders::Gzip.new
      b = TestServer::Encoders::Gzip.new

      expect(a).to eql b
      expect([a, b].uniq.size).to eq 1
      expect([TestServer::Encoders::Null.new, a].min.name).to eq :gzip
    end

    it "requires subclasses to implement encode and decode" do
      expect { described_class.new.encode("x") }.to raise_error NotImplementedError
      expect { described_class.new.decode("x") }.to raise_error NotImplementedError
    end
  end
end
