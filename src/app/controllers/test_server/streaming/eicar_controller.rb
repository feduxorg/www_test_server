module TestServer
  module Streaming
    # Streams the EICAR signature character by character (`count` times), so
    # a virus scanning proxy has to reassemble the body to detect it.
    class EicarController < BaseController
      def show
        stream do
          count.times do
            generate_eicar.each do |char|
              write_chunk { char }
              pause
            end
          end
        end
      end
    end
  end
end
