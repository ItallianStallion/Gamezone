class CreateOrders < ActiveRecord::Migration[7.0]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string :status, null: false, default: "нове"
      t.string :delivery_method, null: false
      t.text :delivery_address
      t.string :payment_method, null: false
      t.decimal :total, precision: 10, scale: 2, null: false, default: 0
      t.timestamps
    end
  end
end
