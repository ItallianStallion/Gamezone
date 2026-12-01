class AddStockRestoredToOrders < ActiveRecord::Migration[7.1]
  def change
    add_column :orders, :stock_restored, :boolean, null: false, default: false
  end
end
