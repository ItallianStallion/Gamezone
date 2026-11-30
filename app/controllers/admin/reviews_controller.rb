class Admin::ReviewsController < Admin::BaseController
  def index = @reviews = Review.includes(:user, :product).order(created_at: :desc).page(params[:page]).per(20)

  def update   # модерація: показати/сховати відгук
    review = Review.find(params[:id])
    review.update(visible: params.require(:review)[:visible])
    redirect_to admin_reviews_path, notice: "Відгук оновлено.", status: :see_other
  end

  def destroy
    Review.find(params[:id]).destroy
    redirect_to admin_reviews_path, notice: "Відгук видалено.", status: :see_other
  end
end
