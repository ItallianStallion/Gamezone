class Admin::ContactMessagesController < Admin::BaseController
  def index = @messages = ContactMessage.order(processed: :asc, created_at: :desc).page(params[:page]).per(20)

  # Позначити обробленим або надіслати відповідь покупцю
  def update
    message = ContactMessage.find(params[:id])
    attributes = params.require(:contact_message).permit(:processed, :reply_text)
    reply = attributes[:reply_text].to_s.strip

    if reply.present?
      message.assign_attributes(reply_text: reply, replied_at: Time.current, processed: true)
      message.save!
      ContactMailer.reply(message).deliver_now
      redirect_to admin_contact_messages_path, notice: "Відповідь надіслано на #{message.email}.", status: :see_other
    else
      message.update!(processed: ActiveModel::Type::Boolean.new.cast(attributes[:processed]))
      redirect_to admin_contact_messages_path, notice: "Звернення оновлено.", status: :see_other
    end
  end
end
