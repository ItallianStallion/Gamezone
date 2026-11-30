class HomeController < ApplicationController
  def index
    # Один запит замість Category.find_by у циклі view
    @categories_by_name = Category.all.index_by(&:name)
  end
end
