class CreateOrderItems < ActiveRecord::Migration[7.0]
  def change
    create_table :order_items do |t|
      t.references :order, null: false, foreign_key: true
      # товар може бути видалений з каталогу, історія замовлень лишається
      t.references :product, null: true, foreign_key: { on_delete: :nullify }
      t.string :product_name, null: false
      t.integer :quantity, null: false
      t.decimal :unit_price, precision: 10, scale: 2, null: false
      t.timestamps
    end
  end
end
