
module TestServer
  module PermittedParams
    class ResolverParameterSanitizer < ParameterSanitizer
      def allowed_parameters
        resolvable + \
          changable
      end
    end
  end
end
