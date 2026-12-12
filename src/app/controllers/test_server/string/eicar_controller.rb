module TestServer
  module String
    # The EICAR anti-virus test signature - virus scanning proxies should block it.
    class EicarController < BaseController
      def show
        render_encoded { generate_eicar.join }
      end
    end
  end
end
