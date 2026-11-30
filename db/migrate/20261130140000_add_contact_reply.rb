class AddContactReply < ActiveRecord::Migration[7.1]
  def change
    add_column :contact_messages, :reply_text, :text
    add_column :contact_messages, :replied_at, :datetime
  end
end
