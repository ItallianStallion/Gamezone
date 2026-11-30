class ContactMailer < ApplicationMailer
  default from: ENV.fetch("MAIL_FROM", "no-reply@gamezone.local")

  def reply(contact_message)
    @message = contact_message
    mail(to: @message.email, subject: "GameZone — відповідь на звернення «#{@message.subject}»")
  end
end
