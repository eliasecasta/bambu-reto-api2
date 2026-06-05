class Order < ApplicationRecord
   # ActiveRecord model representing an order. It intentionally stays thin:
   # business rules (calculations, allocations, notifications) are implemented
   # in `Orders::Create` service objects to keep controllers and models small.
   has_many :line_items, dependent: :destroy
   accepts_nested_attributes_for :line_items

   validates :customer_id, presence: true
   validates :status, presence: true
   validates :discount_percentage, numericality: { only_integer: true, greater_than_or_equal_to: 0, less_than_or_equal_to: 100 }, allow_nil: true

   # NOTE: totals (`subtotal_cents`, `discount_cents`, `total_cents`) are
   # populated by the service object before persisting. Keep model focused on
   # associations/constraints only.
end
