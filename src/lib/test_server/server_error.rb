require "delegate"

module TestServer
  # Decorates an exception with names usable as i18n keys.
  class ServerError < SimpleDelegator
    def name
      class_name.underscore
    end

    def class_name
      __getobj__.class.name
    end
  end
end
