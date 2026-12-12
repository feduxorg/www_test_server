class UserPolicy < ApplicationPolicy
  def index? = admin?
  def show? = admin?
  def create? = admin?
  def update? = admin?
  def destroy? = admin?
  def toggle_approve? = admin?
  def toggle_removable? = admin?
end
