module TestServer
  module String
    # Waits `wait` milliseconds (default 1000, max 300000) before answering
    # with plain data - for testing proxy timeouts with long running requests.
    # Milliseconds match the `wait` parameter of the streaming endpoints.
    class SleepController < BaseController
      DEFAULT_WAIT_MS = 1_000
      MAX_WAIT_MS = 300_000

      def show
        Kernel.sleep(wait_seconds)

        render_encoded { generate_string(string_params[:count]) }
      end

      private

      def wait_seconds
        string_params.fetch(:wait, DEFAULT_WAIT_MS).to_f.clamp(0, MAX_WAIT_MS) / 1_000.0
      end
    end
  end
end
