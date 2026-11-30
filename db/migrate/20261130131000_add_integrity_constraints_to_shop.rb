class AddIntegrityConstraintsToShop < ActiveRecord::Migration[7.1]
  def change
    # Один рядок кошика на товар для покупця і для гостьової сесії
    add_index :cart_items, %i[user_id product_id], unique: true,
              where: "user_id IS NOT NULL",
              name: "index_cart_items_on_user_and_product"
    add_index :cart_items, %i[session_id product_id], unique: true,
              where: "user_id IS NULL",
              name: "index_cart_items_on_guest_session_and_product"

    # Обмеження на рівні PostgreSQL
    add_check_constraint :products, "price >= 0", name: "products_price_non_negative"
    add_check_constraint :products, "stock >= 0", name: "products_stock_non_negative"
    add_check_constraint :cart_items, "quantity > 0", name: "cart_items_quantity_positive"
    add_check_constraint :order_items, "quantity > 0", name: "order_items_quantity_positive"
    add_check_constraint :order_items, "unit_price >= 0", name: "order_items_unit_price_non_negative"
    add_check_constraint :reviews, "rating BETWEEN 1 AND 5", name: "reviews_rating_range"
  end
end
