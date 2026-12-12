# Small core extensions used by TestServer::PermittedParams::ParameterSanitizer
# to normalize query parameters ("on", "yes", "true" => true).

class String
  def to_bool
    return true if match?(/\A(true|t|yes|y|on)\z/i)
    return false if blank? || match?(/\A(false|f|no|n|off)\z/i)

    self
  end
end

class Object
  def to_bool
    self
  end
end

class Hash
  def modify_values(&block)
    each_with_object({}) { |(k, v), h| h[k] = block.call(v) }
  end
end
