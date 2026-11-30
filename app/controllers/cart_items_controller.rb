class CartItemsController < ApplicationController
  # Додавання, зміна кількості (+/-), видалення. Залишок перевіряє валідація CartItem.
  def create
    product = Product.find(params[:product_id])
    item = cart_items.find_or_initialize_by(product_id: product.id)
    if logged_in? then item.user_id = current_user.id else item.session_id = guest_session_id end
    item.quantity = item.persisted? ? item.quantity + 1 : 1
    if item.save
      redirect_back fallback_location: cart_path, notice: "Товар додано до кошика.", status: :see_other
    else
      redirect_back fallback_location: cart_path, alert: item.errors.full_messages.to_sentence, status: :see_other
    end
  end

  def update
    item = cart_items.find(params[:id])
    new_qty = item.quantity + params[:delta].to_i
    if new_qty <= 0
      item.destroy
    elsif !item.update(quantity: new_qty)
      return redirect_to cart_path, alert: item.errors.full_messages.to_sentence, status: :see_other
    end
    redirect_to cart_path, status: :see_other
  end

  def destroy
    cart_items.find(params[:id]).destroy
    redirect_to cart_path, notice: "Позицію видалено.", status: :see_other
  end
end
