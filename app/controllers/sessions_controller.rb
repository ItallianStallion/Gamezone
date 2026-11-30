class SessionsController < ApplicationController
  layout "auth"

  def new; end

  def create
    user = User.find_by(email: params[:email].to_s.strip.downcase)
    if user&.authenticate(params[:password])
      guest_sid = session[:session_id]
      guest_order_ids = Array(session[:guest_order_ids]).dup
      reset_session                                      # захист від session fixation
      session[:user_id] = user.id
      merge_guest_cart!(user, guest_sid)
      attach_guest_orders!(user, guest_order_ids)
      redirect_to(user.admin? ? admin_root_path : root_path, notice: "Ласкаво просимо, #{user.name}!", status: :see_other)
    else
      flash.now[:alert] = "Невірний e-mail або пароль."
      render :new, status: :unprocessable_entity
    end
  end

  def destroy
    reset_session
    redirect_to root_path, notice: "Ви вийшли з акаунта.", status: :see_other
  end
end