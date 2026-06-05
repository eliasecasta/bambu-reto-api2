require 'test_helper'

class OrdersCreateTest < ActiveSupport::TestCase
  test 'creates order and calculates totals with discount' do
    customer = customers(:one)

    params = {
      customer_id: customer.id,
      status: 'pending',
      discount_percentage: 10,
      line_items_attributes: [
        { description: 'A', unit_price_cents: 1000, quantity: 2, discountable: true },
        { description: 'B', unit_price_cents: 500, quantity: 1, discountable: false }
      ]
    }

    result = Orders::Create.new(params).call
    assert result.success?, "expected success, got errors: #{result.errors}"

    order = result.order
    assert_equal 2500, order.subtotal_cents
    assert_equal 200, order.discount_cents
    assert_equal 2300, order.total_cents

    item_a = order.line_items.find { |li| li.description == 'A' }
    item_b = order.line_items.find { |li| li.description == 'B' }

    assert_equal 2000, item_a.subtotal_cents
    assert_equal 200, item_a.discount_cents
    assert_equal 1800, item_a.total_cents

    assert_equal 500, item_b.subtotal_cents
    assert_equal 0, item_b.discount_cents
    assert_equal 500, item_b.total_cents
  end

  test 'does not persist if line item invalid' do
    customer = customers(:one)

    params = {
      customer_id: customer.id,
      status: 'pending',
      discount_percentage: 10,
      line_items_attributes: [
        { description: 'Invalid', unit_price_cents: -100, quantity: 1, discountable: true }
      ]
    }

    before_count = Order.count
    result = Orders::Create.new(params).call
    assert_not result.success?
    assert_equal before_count, Order.count, 'Order should not be persisted on invalid line item'
  end
end
