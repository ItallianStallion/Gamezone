module ApplicationHelper
  def money(value)
    number_to_currency(value, unit: "₴", format: "%n %u", precision: 2, delimiter: " ", separator: ",")
  end

  def stars(rating)
    n = rating.to_f.round
    content_tag(:span, ("★" * n) + ("☆" * (5 - n)), class: "stars", "aria-label": "Оцінка #{rating} з 5")
  end
end
