class Admin::OrdersController < Admin::BaseController
  def index = @orders = Order.includes(:user).order(created_at: :desc).page(params[:page]).per(20)
  def show = @order = Order.includes(:order_items, :user).find(params[:id])

  # Скасування повертає товар на склад; повторне активація — знову списує
  def update
    order = Order.find(params[:id])
    OrderStatusService.new(order, params.require(:order)[:status]).call
    redirect_to admin_order_path(order), notice: "Статус змінено.", status: :see_other
  rescue OrderStatusService::InsufficientStock => e
    redirect_to admin_order_path(order), alert: e.message, status: :see_other
  rescue ActiveRecord::RecordInvalid => e
    redirect_to admin_order_path(order), alert: e.record.errors.full_messages.to_sentence, status: :see_other
  end
end
