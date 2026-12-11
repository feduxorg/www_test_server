
module TestServer
  module PermittedParams
    class UploaderParameterSanitizer < ParameterSanitizer
      def allowed_parameters
        uploadable + \
          changable
      end
    end
  end
end
