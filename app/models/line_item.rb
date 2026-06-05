class LineItem < ApplicationRecord
  belongs_to :order

  validates :description, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # keep model minimal; calculations happen in service objects
  before_validation do
    self.quantity = quantity.to_i
    self.unit_price_cents = unit_price_cents.to_i if unit_price_cents.present?
  end
end
