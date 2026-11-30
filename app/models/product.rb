class Product < ApplicationRecord
  belongs_to :category
  has_many :reviews, dependent: :destroy
  has_many :order_items, dependent: :nullify
  has_many :cart_items, dependent: :destroy
  has_many_attached :images                              # [RAILS] Active Storage

  validates :name, :price, presence: true                # [ВЛАСНА ЛОГІКА]
  validates :price, numericality: { greater_than_or_equal_to: 0 }
  validates :stock, numericality: { only_integer: true, greater_than_or_equal_to: 0 }
  validate :images_format

  # Пошук за назвою, брендом і описом (регістронезалежний)
  scope :search, ->(q) do
    if q.present?
      term = "%#{sanitize_sql_like(q.to_s.downcase)}%"
      where(
        "LOWER(products.name) LIKE :t OR LOWER(COALESCE(products.brand, '')) LIKE :t " \
        "OR LOWER(COALESCE(products.description, '')) LIKE :t",
        t: term
      )
    end
  end
  scope :by_brand,    ->(b)  { where(brand: b) if b.present? }
  # Фільтр за категорією включає товари з підкатегорій
  scope :by_category, ->(id) do
    if id.present?
      category = Category.find_by(id: id)
      ids = category ? category.self_and_descendants.map(&:id) : [id]
      where(category_id: ids)
    end
  end
  scope :price_from,  ->(v)  { where("products.price >= ?", v) if v.present? }
  scope :price_to,    ->(v)  { where("products.price <= ?", v) if v.present? }

  # Середній рейтинг лише за видимими відгуками (reviews передзавантажені через includes)
  def average_rating
    r = reviews.select(&:visible).map(&:rating)
    r.empty? ? nil : (r.sum.to_f / r.size).round(1)
  end

  private

  def images_format
    return unless images.attached?

    errors.add(:images, "можна додати не більше 6 фото") if images.size > 6

    images.each do |image|
      errors.add(:images, "має бути JPEG, PNG або WebP") unless image.content_type.in?(%w[image/jpeg image/png image/webp])
      errors.add(:images, "не має перевищувати 5 МБ") if image.byte_size > 5.megabytes
    end
  end
end
