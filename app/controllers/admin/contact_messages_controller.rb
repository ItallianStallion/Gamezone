class Admin::ContactMessagesController < Admin::BaseController
  def index = @messages = ContactMessage.order(processed: :asc, created_at: :desc).page(params[:page]).per(20)

  def update   # позначити звернення обробленим
    ContactMessage.find(params[:id]).update(processed: params.require(:contact_message)[:processed])
    redirect_to admin_contact_messages_path, notice: "Звернення оновлено.", status: :see_other
  end
end
