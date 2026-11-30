class UsersController < ApplicationController
  layout "auth"

  def new = @user = User.new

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