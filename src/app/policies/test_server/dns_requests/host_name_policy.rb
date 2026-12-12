module TestServer
  module DnsRequests
    class HostNamePolicy < ApplicationPolicy
      def create? = signed_in_member?
    end
  end
end
