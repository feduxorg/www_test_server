module TestServer
  module DnsRequests
    class IpAddressPolicy < ApplicationPolicy
      def create? = signed_in_member?
    end
  end
end
