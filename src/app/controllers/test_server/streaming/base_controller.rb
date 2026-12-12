module TestServer
  module Streaming
    # Shared behavior for the /test_server/streaming/* endpoints: the body is
    # written in chunks with `wait` milliseconds (default 1000) between them,
    # so proxies see a slow, chunked response.
    class BaseController < ApplicationController
      include ActionController::Live

      private

      def parameter_sanitizer
        TestServer::PermittedParams::StreamingParameterSanitizer.new
      end

      def streaming_params
        @streaming_params ||= parameter_sanitizer.use(params, "wait" => 1_000, "count" => 1,
                                                              "base64" => false, "gzip" => false)
      end

      def count
        streaming_params[:count].to_i
      end

      def pause
        sleep(streaming_params[:wait].to_f / 1_000.0)
      end

      def write_chunk(&block)
        response.stream.write(encode(streaming_params, &block))
      end

      def stream
        yield
      ensure
        response.stream.close
      end
    end
  end
end
