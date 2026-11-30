class CartItem < ApplicationRecord
  belongs_to :user, optional: true
  belongs_to :product
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validate :quantity_within_stock

  def subtotal = product.price * quantity

  private

  def quantity_within_stock
    return unless product
    errors.add(:quantity, "перевищує залишок на складі (#{product.stock})") if quantity.to_i > product.stock
  end
end
