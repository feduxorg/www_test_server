class User < ApplicationRecord
  ANONYMOUS_EMAIL = "anonymous".freeze

  devise :database_authenticatable, :trackable

  belongs_to :role, optional: true
  has_many :file_downloads, class_name: "TestServer::FileDownload", dependent: :nullify

  validates :email, presence: true, uniqueness: { case_sensitive: false }
  validates :password, presence: true, length: { within: Devise.password_length }, if: :password_required?

  before_create :set_default_role

  scope :all_but_anonymous, -> { where.not(email: ANONYMOUS_EMAIL) }
  scope :admins, -> { joins(:role).where(roles: { name: "admin" }) }

  def self.anonymous
    find_by(email: ANONYMOUS_EMAIL)
  end

  def role?(name)
    role.present? && role.name.to_sym == name.to_sym
  end

  def anonymous?
    email == ANONYMOUS_EMAIL
  end

  def toggle_approve
    self.approved = !approved?
  end

  def toggle_removable
    self.removable = !removable?
  end

  def last_admin?
    role?(:admin) && User.admins.count < 2
  end

  def active_for_authentication?
    super && approved?
  end

  def inactive_message
    approved? ? super : :not_approved
  end

  private

  def password_required?
    new_record? || password.present?
  end

  def set_default_role
    self.role ||= Role.find_by(name: "user")
  end
end
