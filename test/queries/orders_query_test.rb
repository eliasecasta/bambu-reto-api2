require 'test_helper'

class OrdersQueryTest < ActiveSupport::TestCase
  test 'query filters by customer and status' do
    c1 = customers(:one)
    c2 = customers(:two)

    # create two orders via service
    res1 = Orders::Create.new({ customer_id: c1.id, status: 'pending', discount_percentage: 0, line_items_attributes: [{ description: 'X', unit_price_cents: 100, quantity: 1, discountable: true }] }).call
    res2 = Orders::Create.new({ customer_id: c2.id, status: 'paid', discount_percentage: 0, line_items_attributes: [{ description: 'Y', unit_price_cents: 200, quantity: 1, discountable: true }] }).call

    assert res1.success? && res2.success?

    results_for_c1 = Orders::Query.new(params: { customer_id: c1.id }).call
    assert_includes results_for_c1.map(&:id), res1.order.id
    assert_not_includes results_for_c1.map(&:id), res2.order.id

    results_paid = Orders::Query.new(params: { status: 'paid' }).call
    assert_includes results_paid.map(&:id), res2.order.id
    assert_not_includes results_paid.map(&:id), res1.order.id
  end
end
