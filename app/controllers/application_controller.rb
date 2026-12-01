class ApplicationController < ActionController::Base    # [RAILS] CSRF-захист увімкнено
  helper_method :current_user, :logged_in?, :cart_items, :cart_count, :wishlist_ids, :compare_ids

  private

  # [ВЛАСНА ЛОГІКА] автентифікація через сесію
  def current_user = @current_user ||= User.find_by(id: session[:user_id])
  def logged_in? = current_user.present?

  def require_login!
    redirect_to login_path, alert: "Увійдіть, щоб продовжити." unless logged_in?
  end

  def require_admin!
    redirect_to root_path, alert: "Доступ заборонено." unless current_user&.admin?
  end

  # Кошик гостя за session_id, кошик покупця за user_id
  def guest_session_id = session[:session_id] ||= SecureRandom.hex(16)

  def cart_items
    scope = if logged_in?
      CartItem.where(user_id: current_user.id)
    else
      CartItem.where(session_id: guest_session_id, user_id: nil)
    end
    scope.includes(:product).order(:id)
  end

  def cart_count = cart_items.sum(:quantity)

  def wishlist_ids = session[:wishlist_ids] ||= []
  def compare_ids  = session[:compare_ids] ||= []

  # Після входу гостьовий кошик переноситься в акаунт
  def merge_guest_cart!(user, guest_sid)
    return if guest_sid.blank?

    CartItem.where(session_id: guest_sid, user_id: nil).find_each do |guest_item|
      existing = CartItem.find_by(user_id: user.id, product_id: guest_item.product_id)
      if existing
        # Не перевищуємо залишок на складі; якщо товар розібрали — прибираємо позицію
        merged_quantity = [existing.quantity + guest_item.quantity, guest_item.product.stock].min
        merged_quantity.positive? ? existing.update(quantity: merged_quantity) : existing.destroy
        guest_item.destroy
      elsif guest_item.quantity <= guest_item.product.stock
        guest_item.update(user_id: user.id, session_id: nil)
      else
        guest_item.destroy
      end
    end
  end

  # Гостьові замовлення прив'язуються до акаунта після входу/реєстрації,
  # інакше reset_session робив би їх недоступними
  def attach_guest_orders!(user, order_ids)
    return if order_ids.blank?

    Order.where(id: order_ids, user_id: nil).update_all(user_id: user.id)
  end
end
