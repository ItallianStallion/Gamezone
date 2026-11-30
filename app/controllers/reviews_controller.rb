class ReviewsController < ApplicationController
  before_action :require_login!

  def create
    product = Product.find(params[:product_id])
    review = product.reviews.build(params.require(:review).permit(:rating, :body).merge(user: current_user))
    if review.save
      redirect_to product, notice: "Дякуємо за відгук!", status: :see_other
    else
      redirect_to product, alert: review.errors.full_messages.to_sentence, status: :see_other
    end
  end
end
