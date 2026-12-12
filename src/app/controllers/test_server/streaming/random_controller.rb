module TestServer
  module Streaming
    # Streams `count` chunks of one random character each.
    class RandomController < BaseController
      def show
        stream do
          count.times do
            write_chunk { generate_random_string(1) }
            pause
          end
        end
      end
    end
  end
end
