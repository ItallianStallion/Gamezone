class Admin::DashboardController < Admin::BaseController
  def index
    @stats = {
      "Товарів" => Product.count,
      "Нових замовлень" => Order.where(status: "нове").count,
      "Відгуків (усього)" => Review.count,
      "Необроблених звернень" => ContactMessage.where(processed: false).count
    }
  end
end
