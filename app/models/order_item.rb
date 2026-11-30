class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product, optional: true   # товар можуть видалити з каталогу
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price, :product_name, presence: true   # знімок на момент замовлення
  def subtotal = unit_price * quantity
end
