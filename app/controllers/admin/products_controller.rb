class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: %i[edit update destroy]
  def index = @products = Product.includes(:category).order(:name).page(params[:page]).per(20)
  def new = @product = Product.new
  def create
    @product = Product.new(product_params)
    @product.save ? redirect_to(admin_products_path, notice: "Товар створено.") : render(:new, status: :unprocessable_entity)
  end
  def edit; end
  def update
    @product.update(product_params) ? redirect_to(admin_products_path, notice: "Збережено.") : render(:edit, status: :unprocessable_entity)
  end
  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: "Товар видалено.", status: :see_other
  end

  private
  def set_product = @product = Product.find(params[:id])

  def product_params
    p = params.require(:product).permit(:name, :description, :price, :stock, :brand, :category_id, :specs_json, images: [])
    raw = p.delete(:specs_json)
    p[:specs] = parse_specs(raw) unless raw.nil?         # характеристики вводяться як JSON
    p[:images] = Array(p[:images]).reject(&:blank?) if p.key?(:images)
    p
  end

  def parse_specs(raw)
    raw.blank? ? {} : JSON.parse(raw)
  rescue JSON::ParserError
    {}
  end
end
