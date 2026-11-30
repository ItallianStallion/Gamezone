class AllowGuestOrders < ActiveRecord::Migration[7.1]
  def change
    change_column_null :orders, :user_id, true
    add_column :orders, :guest_name, :string
    add_column :orders, :guest_email, :string
    add_column :orders, :guest_phone, :string
  end
end
