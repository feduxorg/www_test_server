module TestServer
  module String
    # Waits `wait` seconds (default 1, max 300) before answering with plain
    # data - for testing proxy timeouts with long running requests.
    class SleepController < BaseController
      MAX_WAIT = 300

      def show
        Kernel.sleep(wait_seconds)

        render_encoded { generate_string(string_params[:count]) }
      end

      private

      def wait_seconds
        string_params.fetch(:wait, 1).to_f.clamp(0, MAX_WAIT)
      end
    end
  end
end
