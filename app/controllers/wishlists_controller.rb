class WishlistsController < ApplicationController
  def show
    products = Product.where(id: wishlist_ids).includes(:category, :reviews, images_attachments: :blob)
    @products = wishlist_ids.filter_map { |id| products.detect { |product| product.id == id.to_i } }
  end

  def add
    id = params[:product_id].to_i
    wishlist_ids << id unless wishlist_ids.map(&:to_i).include?(id)
    redirect_back fallback_location: products_path, notice: "Додано до вибраного."
  end

  def remove
    wishlist_ids.delete(params[:product_id].to_i)
    redirect_back fallback_location: wishlist_path, notice: "Прибрано з вибраного.", status: :see_other
  end
end
