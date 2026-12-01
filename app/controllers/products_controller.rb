class ProductsController < ApplicationController
  PER_PAGE = 12
  SORTS = {
    "price_asc"  => "products.price ASC",
    "price_desc" => "products.price DESC",
    "new"        => "products.created_at DESC",
    "rating"     => "COALESCE(review_stats.avg_rating, 0) DESC, review_stats.reviews_count DESC",
    "reviews"    => "review_stats.reviews_count DESC, COALESCE(review_stats.avg_rating, 0) DESC"
  }.freeze

  SORT_LABELS = {
    "new" => "Спочатку нові", "price_asc" => "Ціна: зростання", "price_desc" => "Ціна: спадання",
    "rating" => "За рейтингом", "reviews" => "За кількістю відгуків"
  }.freeze

  def index
    # Статистика відгуків для сортування за рейтингом/кількістю (лише видимі)
    ratings_sql = Review.visible
                         .group(:product_id)
                         .select("product_id, AVG(rating) AS avg_rating, COUNT(*) AS reviews_count")
                         .to_sql

    @products = Product.includes(:category, :reviews, images_attachments: :blob)
                       .joins("LEFT JOIN (#{ratings_sql}) review_stats ON review_stats.product_id = products.id")
                       .search(params[:q]).by_brand(params[:brand]).by_category(params[:category_id])
                       .price_from(params[:price_min]).price_to(params[:price_max])
                       .order(Arel.sql(SORTS.fetch(params[:sort], SORTS["new"])))
                       .page(params[:page]).per(PER_PAGE)
    @brands = Product.where.not(brand: [nil, ""]).distinct.order(:brand).pluck(:brand)

    # Активні фільтри — щоб користувач бачив, що застосовано (і міг зняти)
    @active_filters = []
    @active_filters << { key: "q", label: "Пошук", value: params[:q] } if params[:q].present?
    if params[:category_id].present?
      category_name = Category.find_by(id: params[:category_id])&.name || params[:category_id]
      @active_filters << { key: "category_id", label: "Категорія", value: category_name }
    end
    @active_filters << { key: "brand", label: "Бренд", value: params[:brand] } if params[:brand].present?
    @active_filters << { key: "price_min", label: "Ціна від", value: "#{params[:price_min]} ₴" } if params[:price_min].present?
    @active_filters << { key: "price_max", label: "Ціна до", value: "#{params[:price_max]} ₴" } if params[:price_max].present?
    if params[:sort].present? && params[:sort] != "new"
      @active_filters << { key: "sort", label: "Сортування", value: SORT_LABELS.fetch(params[:sort], params[:sort]) }
    end

    # Авто-фільтри оновлюють тільки Turbo Frame з результатами —
    # форма (і поле вводу з фокусом) залишається на сторінці.
    if request.headers["Turbo-Frame"].present?
      render partial: "products/results", locals: { products: @products, active_filters: @active_filters }, layout: false
    end
  end

  def show
    # Недавно переглянуті товари (до 6 останніх у сесії)
    viewed = session[:recently_viewed_ids] ||= []
    viewed.delete(params[:id].to_i)
    viewed.unshift(params[:id].to_i)
    session[:recently_viewed_ids] = viewed.first(6)

    # Відгуки та їхні автори завантажуються одним запитом, без N+1
    @product = Product.includes(:category, reviews: :user).find(params[:id])
    @reviews = @product.reviews.select(&:visible).sort_by(&:created_at).reverse
    @review = Review.new
    @already_reviewed = logged_in? && @product.reviews.any? { |review| review.user_id == current_user.id }
  end
end
