class CreateReviews < ActiveRecord::Migration[7.0]
  def change
    create_table :reviews do |t|
      t.references :user, null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :rating, null: false
      t.text :body
      t.boolean :visible, null: false, default: true
      t.timestamps
    end
    add_index :reviews, %i[user_id product_id], unique: true
  end
end
