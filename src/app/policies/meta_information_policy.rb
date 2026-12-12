class MetaInformationPolicy < ApplicationPolicy
  def index? = signed_in_member?
end
