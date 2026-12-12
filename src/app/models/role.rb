class Role < ApplicationRecord
  NAMES = %w[admin user guest].freeze

  has_many :users, dependent: :restrict_with_error

  validates :name, presence: true, uniqueness: true
end
