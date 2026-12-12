module TestServer
  class FileDownloadsController < ApplicationController
    before_action :authenticate_user!, only: %i[new create edit update destroy]
    before_action :set_file_download, only: %i[show edit update destroy]

    add_breadcrumb I18n.t("views.root.link"), :root_path
    add_breadcrumb I18n.t("views.file_downloads.link"), :test_server_file_downloads_path

    # GET /test_server/file_downloads
    def index
      authorize FileDownload
      @file_downloads = FileDownload.includes(:user, file_attachment: :blob).order(:label)
    end

    # GET /test_server/file_downloads/1
    def show
      add_breadcrumb @file_download.name
    end

    # GET /test_server/file_downloads/new
    def new
      @file_download = FileDownload.new
      authorize @file_download
    end

    # GET /test_server/file_downloads/1/edit
    def edit; end

    # GET /test_server/file_downloads/by-label/:label
    #
    # Sends the file as a single response with Content-Length and
    # Content-Disposition: attachment - the case proxies usually inspect.
    def by_label
      @file_download = FileDownload.find_by!(label: params[:label])
      authorize @file_download

      blob = @file_download.file.blob
      options = { type: @file_download.mime_type, disposition: "attachment", filename: @file_download.name }

      if blob.service.respond_to?(:path_for)
        send_file blob.service.path_for(blob.key), **options
      else
        send_data blob.download, **options
      end
    end

    # POST /test_server/file_downloads
    def create
      @file_download = FileDownload.new(file_download_params)
      @file_download.user = current_user
      authorize @file_download

      analyze(@file_download, file_download_params[:file])

      if @file_download.save
        redirect_to @file_download, notice: "File was successfully created.", status: :see_other
      else
        render :new, status: :unprocessable_content
      end
    end

    # PATCH/PUT /test_server/file_downloads/1
    def update
      @file_download.assign_attributes(file_download_params)
      @file_download.user = current_user
      analyze(@file_download, file_download_params[:file]) if file_download_params[:file].present?

      if @file_download.save
        redirect_to @file_download, notice: "File was successfully updated.", status: :see_other
      else
        render :edit, status: :unprocessable_content
      end
    end

    # DELETE /test_server/file_downloads/1
    def destroy
      @file_download.destroy!

      redirect_to test_server_file_downloads_path, notice: "File was successfully destroyed.", status: :see_other
    end

    private

    def set_file_download
      @file_download = FileDownload.find(params[:id])
      authorize @file_download
    end

    def file_download_params
      params.fetch(:test_server_file_download, {}).permit(:file, :label)
    end

    # Runs virus scan, file type detection and SHA256 on the upload and stores
    # the results with the record.
    def analyze(record, upload)
      return if upload.blank?

      file = UploadedFile.new(upload)
      [FilePermissionsRelaxer.new, VirusDetector.new, FiletypeDetector.new, Sha256Calculator.new].each { |op| op.use(file) }

      record.virus_id = file.virus_id
      record.filetype = file.filetype
      record.checksum = file.checksum.first.to_s
    end
  end
end
