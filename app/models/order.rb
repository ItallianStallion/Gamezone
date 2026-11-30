class Order < ApplicationRecord
  STATUSES = ["нове", "очікує оплати", "оплачене", "відправлене", "виконане", "скасоване"].freeze
  DELIVERY = ["самовивіз", "кур'єр", "відділення"].freeze
  PAYMENT  = %w[онлайн післяплата].freeze

  belongs_to :user
  has_many :order_items, dependent: :destroy

  validates :status, inclusion: { in: STATUSES }
  validates :delivery_method, inclusion: { in: DELIVERY }
  validates :payment_method, inclusion: { in: PAYMENT }
  validates :delivery_address, presence: true, unless: -> { delivery_method == "самовивіз" }
end
