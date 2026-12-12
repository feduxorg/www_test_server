class GeneratorPolicy < ApplicationPolicy
  def index? = signed_in_member?
end
