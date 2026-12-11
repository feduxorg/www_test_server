module TestServer
  class Encoder
    include Comparable

    def name
      self.class.to_s.demodulize.underscore.to_sym
    end

    def encode(string)
      raise NotImplementedError, "#{self.class} must implement #encode"
    end

    def decode(string)
      raise NotImplementedError, "#{self.class} must implement #decode"
    end

    def name?(n)
      name == n
    end

    def eql?(other)
      name? other.name
    end

    def hash
      name.hash
    end

    def <=>(other)
      name <=> other.name
    end
  end
end
