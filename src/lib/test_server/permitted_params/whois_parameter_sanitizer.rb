
module TestServer
  module PermittedParams
    class WhoisParameterSanitizer < ParameterSanitizer
      def allowed_parameters
        whoisable + \
          changable
      end
    end
  end
end
