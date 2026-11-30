class OrdersController < ApplicationController
  before_action :require_login!
  class OutOfStock < StandardError; end

  def index
    @orders = current_user.orders.order(created_at: :desc)
  end

  def show
    @order = current_user.orders.includes(:order_items).find(params[:id])
  end

  def new
    @items = cart_items
    return redirect_to(cart_path, alert: "Кошик порожній.") if @items.empty?
    @order = Order.new(delivery_method: Order::DELIVERY.first, payment_method: Order::PAYMENT.first)
  end

  # Перенесення CartItem -> OrderItem і списання stock в одній транзакції БД
  def create
    items = cart_items.to_a
    return redirect_to(cart_path, alert: "Кошик порожній.") if items.empty?

    order = current_user.orders.build(order_params.merge(status: "нове"))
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
    redirect_to order_path(order), notice: "Замовлення оформлено.", status: :see_other
  rescue OutOfStock => e
    redirect_to cart_path, alert: e.message, status: :see_other
  rescue ActiveRecord::RecordInvalid
    @items = items
    @order = order
    render :new, status: :unprocessable_entity
  end

  private

  def order_params = params.require(:order).permit(:delivery_method, :delivery_address, :payment_method)
end
