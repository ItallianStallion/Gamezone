class User < ApplicationRecord
  has_secure_password                                   # [RAILS] bcrypt
  has_many :orders, dependent: :restrict_with_error     # [ВЛАСНА ЛОГІКА]
  has_many :reviews, dependent: :destroy
  has_many :cart_items, dependent: :destroy

  ROLES = %w[customer admin].freeze

  before_validation { self.email = email.to_s.strip.downcase }
  validates :name, presence: true
  validates :email, presence: true, uniqueness: { case_sensitive: false },
                    format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 8 }, if: -> { password.present? || new_record? }
  validates :role, inclusion: { in: ROLES }

  def admin? = role == "admin"
end
