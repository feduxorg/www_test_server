module TestServer
  class WhoisRequestPolicy < ApplicationPolicy
    def create? = signed_in_member?
  end
end
