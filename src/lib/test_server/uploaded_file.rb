module TestServer
  # Wraps an uploaded file (ActionDispatch::Http::UploadedFile) and collects
  # the results of the operations run against it.
  class UploadedFile
    NullUpload = Data.define(:path, :original_filename, :size) do
      def initialize(path: nil, original_filename: nil, size: 0) = super
    end

    attr_accessor :filetype, :virus_id
    attr_reader :checksum

    def initialize(uploaded_file)
      @uploaded_file = uploaded_file.respond_to?(:tempfile) ? uploaded_file : NullUpload.new
      @checksum = []
    end

    # Each assignment adds another checksum (SHA256, MD5, ...).
    def checksum=(sum)
      @checksum << sum
    end

    def path
      @uploaded_file.path.to_s
    end

    def name
      File.basename(@uploaded_file.original_filename.to_s)
    end

    def blank?
      raw_size.zero?
    end

    def has_filetype?
      filetype.present?
    end

    def contains_virus?
      virus_id.present?
    end

    def has_checksum?
      checksum.present?
    end

    def raw_size
      @uploaded_file.size || 0
    end

    # @return [Hash{Symbol => FileSize::Entry}] keyed by :b, :kib, :mib, :gib
    def size
      FileSize.new(raw_size).to_h
    end
  end
end
