module TestServer
  module String
    # Shared parameters for the /test_server/string/* endpoints.
    #
    # Query parameters: count (repetitions), base64 / base64_strict / gzip
    # (encoders, "on"/"yes"/"true"), expires (cache max-age in seconds),
    # wait (seconds, sleep endpoint only).
    class BaseController < ApplicationController
      private

      def parameter_sanitizer
        TestServer::PermittedParams::StringParameterSanitizer.new
      end

      def string_params
        @string_params ||= parameter_sanitizer.use(params, "count" => 1, "base64" => false, "gzip" => false)
      end

      def render_encoded(&block)
        render plain: encode(string_params, &block)
      end
    end
  end
end
