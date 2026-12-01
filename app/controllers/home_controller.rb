class HomeController < ApplicationController
  def index
    # Один запит замість Category.find_by у циклі view
    @categories_by_name = Category.all.index_by(&:name)

    # Недавно переглянуті товари
    ids = Array(session[:recently_viewed_ids])
    products = Product.where(id: ids).includes(:category, images_attachments: :blob)
    @recently_viewed = ids.filter_map { |id| products.detect { |product| product.id == id.to_i } }
  end
end
