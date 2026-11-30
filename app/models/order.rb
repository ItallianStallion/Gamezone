class Order < ApplicationRecord
  STATUSES = ["нове", "очікує оплати", "оплачене", "відправлене", "виконане", "скасоване"].freeze
  DELIVERY = ["самовивіз", "кур'єр", "відділення"].freeze
  PAYMENT  = %w[онлайн післяплата].freeze

  belongs_to :user, optional: true                      # замовлення можна оформити без акаунта
  has_many :order_items, dependent: :destroy

  validates :status, inclusion: { in: STATUSES }
  validates :delivery_method, inclusion: { in: DELIVERY }
  validates :payment_method, inclusion: { in: PAYMENT }
  validates :delivery_address, presence: true, unless: -> { delivery_method == "самовивіз" }

  # Для гостьового замовлення потрібні контактні дані
  with_options unless: -> { user.present? } do
    validates :guest_name, presence: true
    validates :guest_email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  end

  def customer_name = user&.name || guest_name
  def customer_email = user&.email || guest_email
end
