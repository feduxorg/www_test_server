module TestServer
  module String
    # "Plain Data\n" repeated `count` times.
    class PlainController < BaseController
      def show
        render_encoded { generate_string(string_params[:count]) }
      end
    end
  end
end
