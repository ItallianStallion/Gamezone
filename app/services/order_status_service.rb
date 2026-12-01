# Зміна статусу замовлення з урахуванням залишків на складі.
# При скасуванні товар повертається, при повторному актуалізації — знову списується.
class OrderStatusService
  class InsufficientStock < StandardError; end

  def initialize(order, new_status)
    @order = order
    @new_status = new_status
  end

  def call
    Order.transaction do
      @order.lock!
      old_status = @order.status

      unless old_status == @new_status
        if cancelled?(@new_status) && !cancelled?(old_status)
          restore_stock! unless @order.stock_restored?
          @order.stock_restored = true
        elsif !cancelled?(@new_status) && cancelled?(old_status) && @order.stock_restored?
          reserve_stock!
          @order.stock_restored = false
        end
      end

      @order.update!(status: @new_status)
    end

    @order
  end

  private

  def cancelled?(status) = status == "скасоване"

  def items = @order.order_items.includes(:product)

  def restore_stock!
    items.each do |item|
      product = item.product
      next unless product

      product.with_lock { product.increment!(:stock, item.quantity) }
    end
  end

  def reserve_stock!
    # Спочатку перевіряємо всі позиції, щоб не списати частково
    items.each do |item|
      product = item.product
      next unless product

      if product.stock < item.quantity
        raise InsufficientStock, "Недостатньо «#{product.name}» на складі (залишок: #{product.stock})."
      end
    end

    items.each do |item|
      product = item.product
      next unless product

      product.with_lock { product.decrement!(:stock, item.quantity) }
    end
  end
end
