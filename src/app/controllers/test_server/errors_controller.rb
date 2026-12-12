module TestServer
  # Exceptions app (config.exceptions_app): renders every error inside the
  # normal layout with the correct HTTP status code.
  class ErrorsController < ApplicationController
    skip_before_action :verify_authenticity_token

    add_breadcrumb I18n.t("views.root.link"), :root_path

    def show
      @status = wrapper.status_code
      @details = details

      respond_to do |format|
        format.html { render status: @status }
        format.any { head @status }
      end
    end

    private

    def exception
      request.env["action_dispatch.exception"]
    end

    def wrapper
      @wrapper ||= ActionDispatch::ExceptionWrapper.new(request.env["action_dispatch.backtrace_cleaner"], exception)
    end

    def details
      error = ServerError.new(exception)
      rescue_response = ActionDispatch::ExceptionWrapper.rescue_responses.fetch(error.class_name, :internal_server_error)
      default_title = Rack::Utils::HTTP_STATUS_CODES.fetch(@status, error.class_name)

      I18n.with_options(scope: [:exception, :show, rescue_response],
                        exception_name: error.class_name, exception_message: error.message) do |i18n|
        {
          title: i18n.t("#{error.name}.title", default: i18n.t(:title, default: default_title)),
          description: i18n.t("#{error.name}.description", default: i18n.t(:description, default: error.message))
        }
      end
    end
  end
end
