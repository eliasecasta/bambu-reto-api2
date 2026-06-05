class Order < ApplicationRecord
   has_many :line_items, dependent: :destroy
   accepts_nested_attributes_for :line_items

   validates :customer_id, presence: true
   validates :status, presence: true
   validates :discount_percentage, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

   # Business logic (totals, discounts, notification) lives in service objects
end
