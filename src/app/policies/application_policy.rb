# Base policy: deny everything, plus role helpers shared by all policies.
#
# Roles: admin (everything), user (test features + file management),
# guest / not signed in (public test pages and downloads only).
class ApplicationPolicy
  attr_reader :user, :record

  def initialize(user, record)
    @user = user
    @record = record
  end

  def index? = false
  def show? = false
  def create? = false
  def new? = create?
  def update? = false
  def edit? = update?
  def destroy? = false

  private

  def admin? = user.present? && user.role?(:admin)
  def member? = user.present? && user.role?(:user)
  def signed_in_member? = admin? || member?
  def guest? = user.blank?
end
