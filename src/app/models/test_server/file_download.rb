module TestServer
  # A file uploaded by a user that anybody can download again (by id or by
  # label) - e.g. to test how proxies handle downloads of certain file types.
  class FileDownload < ApplicationRecord
    self.table_name = "file_downloads"

    has_one_attached :file

    belongs_to :user, optional: true

    validates :file, presence: true
    validates :label, presence: true, uniqueness: true

    def name
      file.attached? ? file.filename.to_s : ""
    end

    def mime_type
      (file.attached? && file.content_type.presence) || "application/octet-stream"
    end

    def size
      FileSize.new(file.attached? ? file.byte_size : 0).to_s
    end
  end
end
