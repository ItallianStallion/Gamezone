class ComparisonsController < ApplicationController
  MAX_ITEMS = 4

  def show
    products = Product.where(id: compare_ids).includes(:category, :reviews)
    @products = compare_ids.filter_map { |id| products.detect { |product| product.id == id.to_i } }
    @spec_keys = @products.flat_map { |product| product.specs.keys }.uniq
  end

  def add
    id = params[:product_id].to_i
    if compare_ids.map(&:to_i).include?(id)
      redirect_back fallback_location: compare_path, notice: "Товар уже в порівнянні."
    elsif compare_ids.size >= MAX_ITEMS
      redirect_back fallback_location: compare_path, alert: "Можна порівняти не більше #{MAX_ITEMS} товарів.", status: :see_other
    else
      compare_ids << id
      redirect_back fallback_location: products_path, notice: "Додано до порівняння."
    end
  end

  def remove
    compare_ids.delete(params[:product_id].to_i)
    redirect_back fallback_location: compare_path, notice: "Прибрано з порівняння.", status: :see_other
  end

  def clear
    session.delete(:compare_ids)
    redirect_to compare_path, notice: "Порівняння очищено.", status: :see_other
  end
end
