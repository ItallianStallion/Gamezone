class Admin::ProductsController < Admin::BaseController
  before_action :set_product, only: %i[edit update destroy]
  def index = @products = Product.includes(:category).order(:name).page(params[:page]).per(20)
  def new = @product = Product.new

  def create
    images = Array(params.dig(:product, :images)).reject(&:blank?)
    @product = Product.new(product_params)
    return invalid_images!(:new) unless valid_images?(images)

    if @product.save
      @product.images.attach(images) if images.any?
      redirect_to(admin_products_path, notice: "Товар створено.")
    else
      render(:new, status: :unprocessable_entity)
    end
  end

  def edit; end

  def update
    remove_ids = Array(params.dig(:product, :remove_image_ids)).reject(&:blank?)
    @product.images_attachments.where(id: remove_ids).find_each(&:purge_later) if remove_ids.any?

    images = Array(params.dig(:product, :images)).reject(&:blank?)
    return invalid_images!(:edit) unless valid_images?(images)

    if @product.update(product_params)
      @product.images.attach(images) if images.any?   # додаємо, а не замінюємо
      redirect_to(admin_products_path, notice: "Збережено.")
    else
      render(:edit, status: :unprocessable_entity)
    end
  end

  def destroy
    @product.destroy
    redirect_to admin_products_path, notice: "Товар видалено.", status: :see_other
  end

  private

  def set_product = @product = Product.find(params[:id])

  def valid_images?(images)
    images.all? do |file|
      file.content_type.in?(%w[image/jpeg image/png image/webp]) && file.size <= 5.megabytes
    end
  end

  def invalid_images!(view)
    @product.errors.add(:images, "має бути JPEG, PNG або WebP до 5 МБ")
    render(view, status: :unprocessable_entity)
  end

  def product_params
    p = params.require(:product).permit(:name, :description, :price, :stock, :brand, :category_id,
                                        :specs_json, images: [], remove_image_ids: [])
    raw = p.delete(:specs_json)
    p[:specs] = parse_specs(raw) unless raw.nil?         # характеристики вводяться як JSON

    # Порожній file_field не повинен видаляти чи замінювати наявні фото
    p.delete(:images)
    p.delete(:remove_image_ids)
    p
  end

  def parse_specs(raw)
    raw.blank? ? {} : JSON.parse(raw)
  rescue JSON::ParserError
    {}
  end
end
