class ContactMessagesController < ApplicationController
  layout "auth_wide"
  
  def new
    @message = ContactMessage.new(name: current_user&.name, email: current_user&.email)
  end

  def create
    @message = ContactMessage.new(params.require(:contact_message).permit(:name, :email, :subject, :body))
    if @message.save
      redirect_to root_path, notice: "Повідомлення надіслано. Дякуємо!", status: :see_other
    else
      render :new, status: :unprocessable_entity
    end
  end
end
