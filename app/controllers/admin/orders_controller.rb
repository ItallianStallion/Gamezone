class Admin::OrdersController < Admin::BaseController
  def index = @orders = Order.includes(:user).order(created_at: :desc).page(params[:page]).per(20)
  def show = @order = Order.includes(:order_items, :user).find(params[:id])

  def update   # зміна статусу замовлення
    order = Order.find(params[:id])
    if order.update(status: params.require(:order)[:status])
      redirect_to admin_order_path(order), notice: "Статус змінено.", status: :see_other
    else
      redirect_to admin_order_path(order), alert: order.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
