class OrdersController < ApplicationController
  class OutOfStock < StandardError; end

  before_action :require_login!, only: :index

  def index
    @orders = current_user.orders.order(created_at: :desc)
  end

  def show
    @order = Order.includes(:order_items).find_by(id: params[:id])
    unless @order && accessible_order?(@order)
      redirect_to root_path, alert: "Замовлення не знайдено."
      return
    end
  end

  def new
    @items = cart_items
    return redirect_to(cart_path, alert: "Кошик порожній.") if @items.empty?

    @order = Order.new(delivery_method: Order::DELIVERY.first, payment_method: Order::PAYMENT.first)
  end

  # Гість може оформити замовлення без реєстрації — контактні дані зберігаються в замовленні
  def create
    items = cart_items.to_a
    return redirect_to(cart_path, alert: "Кошик порожній.") if items.empty?

    order = if logged_in?
      current_user.orders.build(order_params.merge(status: "нове"))
    else
      Order.new(order_params.merge(status: "нове"))
    end

    ActiveRecord::Base.transaction do
      total = 0
      items.each do |ci|
        product = Product.lock.find(ci.product_id)
        raise OutOfStock, "Недостатньо «#{product.name}» на складі (залишок: #{product.stock})." if product.stock < ci.quantity
        order.order_items.build(product: product, product_name: product.name,
                                quantity: ci.quantity, unit_price: product.price)
        product.update!(stock: product.stock - ci.quantity)
        total += product.price * ci.quantity
      end
      order.total = total
      order.save!
      CartItem.where(id: items.map(&:id)).destroy_all
    end

    guest_order_ids << order.id.to_s unless logged_in?
    redirect_to order_path(order), notice: "Замовлення оформлено.", status: :see_other
  rescue OutOfStock => e
    redirect_to cart_path, alert: e.message, status: :see_other
  rescue ActiveRecord::RecordInvalid
    @items = items
    @order = order
    render :new, status: :unprocessable_entity
  end

  private

  def order_params
    params.require(:order).permit(:delivery_method, :delivery_address, :payment_method,
                                  :guest_name, :guest_email, :guest_phone)
  end

  # Гостьові замовлення доступні лише в тій самій сесії браузера
  def guest_order_ids
    session[:guest_order_ids] ||= []
  end

  def accessible_order?(order)
    if logged_in?
      order.user_id == current_user.id || guest_order_ids.include?(order.id.to_s)
    else
      guest_order_ids.include?(order.id.to_s)
    end
  end
end
