module TestServer
  class FileDownloadPolicy < ApplicationPolicy
    def index? = signed_in_member? || guest?
    def show? = signed_in_member? || guest?
    def by_label? = true
    def create? = signed_in_member?
    def update? = signed_in_member?
    def destroy? = signed_in_member?
  end
end
