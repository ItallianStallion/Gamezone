class Admin::CategoriesController < Admin::BaseController
  before_action :set_category, only: %i[edit update destroy]
  def index = @categories = Category.includes(:parent).order(:name)
  def new = @category = Category.new
  def create
    @category = Category.new(category_params)
    @category.save ? redirect_to(admin_categories_path, notice: "Категорію створено.") : render(:new, status: :unprocessable_entity)
  end
  def edit; end
  def update
    @category.update(category_params) ? redirect_to(admin_categories_path, notice: "Збережено.") : render(:edit, status: :unprocessable_entity)
  end
  def destroy
    if @category.destroy
      redirect_to admin_categories_path, notice: "Категорію видалено.", status: :see_other
    else
      redirect_to admin_categories_path, alert: @category.errors.full_messages.to_sentence, status: :see_other
    end
  end

  private
  def set_category = @category = Category.find(params[:id])
  def category_params = params.require(:category).permit(:name, :parent_id)
end
