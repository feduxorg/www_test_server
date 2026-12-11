module TestServer
  # Human readable file size in B, KiB, MiB and GiB.
  class FileSize
    UNITS = { b: ["B", 0], kib: ["KiB", 10], mib: ["MiB", 20], gib: ["GiB", 30] }.freeze

    Entry = Data.define(:value, :suffix) do
      def to_s = "#{value} #{suffix}"
    end

    attr_reader :bytes

    def initialize(bytes)
      @bytes = bytes.to_i
    end

    # @return [Hash{Symbol => Entry}]
    def to_h
      UNITS.to_h do |key, (suffix, exponent)|
        value = exponent.zero? ? bytes.to_s : format("%.2f", bytes.to_f / (2**exponent))
        [key, Entry.new(value: value, suffix: suffix)]
      end
    end

    def to_s
      to_h.values.map(&:to_s).join(", ")
    end
  end
end
