class LineItem < ApplicationRecord
  # Represents an individual line item in an order. Values are stored in
  # integer cents (`unit_price_cents`, `subtotal_cents`, etc.) to avoid
  # floating point rounding issues.
  belongs_to :order

  validates :description, presence: true
  validates :quantity, numericality: { only_integer: true, greater_than: 0 }
  validates :unit_price_cents, numericality: { only_integer: true, greater_than_or_equal_to: 0 }

  # Keep the model focused on persistence concerns. Calculations (subtotal,
  # discount allocation, total) are performed in service objects prior to
  # saving to the DB.
  before_validation do
    # Normalize values coming from params to integers.
    self.quantity = quantity.to_i
    self.unit_price_cents = unit_price_cents.to_i if unit_price_cents.present?
  end
end
