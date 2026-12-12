module TestServer
  module Streaming
    # Streams `count` chunks "1: data", "2: data", ...
    class PlainController < BaseController
      def show
        stream do
          count.times do |n|
            write_chunk { "#{n + 1}: data" }
            pause
          end
        end
      end
    end
  end
end
