class UsersController < ApplicationController
  layout "auth"

  def new
    @user = User.new

    # Попередньо заповнюємо дані з останнього гостьового замовлення
    last_guest_order = Order.where(id: Array(session[:guest_order_ids])).order(id: :desc).detect do |order|
      email = order.customer_email.to_s.downcase
      email.present? && !User.where("LOWER(email) = ?", email).exists?
    end

    if last_guest_order
      @user.name = last_guest_order.customer_name
      @user.email = last_guest_order.customer_email
    end
  end

  def create
    # role не входить у permit: самореєстрація завжди створює customer
    @user = User.new(params.require(:user).permit(:name, :email, :password, :password_confirmation))
    if @user.save
      guest_sid = session[:session_id]
      guest_order_ids = Array(session[:guest_order_ids]).dup
      reset_session
      session[:user_id] = @user.id
      merge_guest_cart!(@user, guest_sid)
      attach_guest_orders!(@user, guest_order_ids)
      redirect_to root_path, notice: "Реєстрація успішна.", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end
end