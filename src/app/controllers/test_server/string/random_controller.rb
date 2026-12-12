module TestServer
  module String
    # `count` random characters (including multi-byte UTF-8 characters).
    class RandomController < BaseController
      def show
        render_encoded { generate_random_string(string_params[:count]) }
      end
    end
  end
end
