class CartsController < ApplicationController
  def show
    @items = cart_items
    @total = @items.sum(&:subtotal)
  end

  def clear
    cart_items.destroy_all
    redirect_to cart_path, notice: "Кошик очищено.", status: :see_other
  end
end
