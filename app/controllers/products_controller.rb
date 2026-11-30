class ProductsController < ApplicationController
  PER_PAGE = 12
  SORTS = { "price_asc" => "products.price ASC", "price_desc" => "products.price DESC",
            "new" => "products.created_at DESC" }.freeze

  def index
    # Фільтри + includes (проти N+1) + пагінація 12 на сторінку
    @products = Product.includes(:category, :reviews, images_attachments: :blob)
                       .search(params[:q]).by_brand(params[:brand]).by_category(params[:category_id])
                       .price_from(params[:price_min]).price_to(params[:price_max])
                       .order(Arel.sql(SORTS.fetch(params[:sort], SORTS["new"])))
                       .page(params[:page]).per(PER_PAGE)
    @categories = Category.order(:name)
    @brands = Product.where.not(brand: [nil, ""]).distinct.order(:brand).pluck(:brand)

    # Авто-фільтри оновлюють тільки Turbo Frame з результатами —
    # форма (і поле вводу з фокусом) залишається на сторінці.
    if request.headers["Turbo-Frame"].present?
      render partial: "products/results", locals: { products: @products }, layout: false
    end
  end

  def show
    # Відгуки та їхні автори завантажуються одним запитом, без N+1
    @product = Product.includes(:category, reviews: :user).find(params[:id])
    @reviews = @product.reviews.select(&:visible).sort_by(&:created_at).reverse
    @review = Review.new
    @already_reviewed = logged_in? && @product.reviews.any? { |review| review.user_id == current_user.id }
  end
end
