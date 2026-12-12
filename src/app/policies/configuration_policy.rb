class ConfigurationPolicy < ApplicationPolicy
  def index? = admin?
end
