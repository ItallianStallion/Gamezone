class ContactMessage < ApplicationRecord
  validates :name, :subject, :body, presence: true
  validates :email, presence: true, format: { with: URI::MailTo::EMAIL_REGEXP }
end
