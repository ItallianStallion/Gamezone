class CreateProducts < ActiveRecord::Migration[7.0]
  def change
    create_table :products do |t|
      t.string :name, null: false
      t.text :description
      t.decimal :price, precision: 10, scale: 2, null: false
      t.integer :stock, null: false, default: 0
      t.string :brand
      t.json :specs, null: false, default: {}
      t.references :category, null: false, foreign_key: true
      t.timestamps
    end
    add_index :products, :brand
  end
end
