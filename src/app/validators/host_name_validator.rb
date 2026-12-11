class HostNameValidator < ActiveModel::EachValidator
  HOST_NAME = /\A(?:[[:alnum:]_-]+\.)*[[:alnum:]_-]+\.?\z/

  def validate_each(record, attribute, value)
    return if HOST_NAME.match?(value.to_s)

    record.errors.add(attribute, :invalid)
  end
end
