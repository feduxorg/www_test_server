require "ipaddr"

class IpAddressValidator < ActiveModel::EachValidator
  def validate_each(record, attribute, value)
    IPAddr.new(value.to_s)
  rescue IPAddr::Error
    record.errors.add(attribute, :invalid)
  end
end
