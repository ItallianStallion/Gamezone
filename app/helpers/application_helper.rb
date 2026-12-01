module ApplicationHelper
  def money(value)
    number_to_currency(value, unit: "₴", format: "%n %u", precision: 2, delimiter: " ", separator: ",")
  end

  def stars(rating)
    n = rating.to_f.round
    content_tag(:span, ("★" * n) + ("☆" * (5 - n)), class: "stars", "aria-label": "Оцінка #{rating} з 5")
  end

  def wishlisted?(product) = wishlist_ids.map(&:to_i).include?(product.id)
  def compared?(product)  = compare_ids.map(&:to_i).include?(product.id)

  # Категорії з підкатегоріями для селектів: батьківська + "— дочірня"
  def category_options(exclude_id: nil)
    roots = Category.where(parent_id: nil)
    roots = roots.where.not(id: exclude_id) if exclude_id.present?
    roots.order(:name).flat_map do |root|
      children = root.subcategories
      children = children.where.not(id: exclude_id) if exclude_id.present?
      [[root.name, root.id]] + children.order(:name).map { |child| ["— #{child.name}", child.id] }
    end
  end
end
