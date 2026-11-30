class Category < ApplicationRecord
  belongs_to :parent, class_name: "Category", optional: true
  has_many :subcategories, class_name: "Category", foreign_key: :parent_id, dependent: :nullify
  has_many :products, dependent: :restrict_with_error

  validates :name, presence: true
  validate :parent_cannot_be_self_or_descendant

  # Категорія разом із усіма вкладеними підкатегоріями
  def self_and_descendants
    [self] + subcategories.flat_map(&:self_and_descendants)
  end

  private

  def parent_cannot_be_self_or_descendant
    return if parent.blank?

    if self_and_descendants.include?(parent)
      errors.add(:parent, "не може бути собою або власною підкатегорією")
    end
  end
end
