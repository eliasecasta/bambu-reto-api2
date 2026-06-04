class CustomersController < ApplicationController
  def show
    @customer = Customer.find(params[:id])
    @recent_orders = Order.where(customer_id: @customer.id)
                          .order(created_at: :desc)
                          .limit(10)
    @total_spent = @recent_orders.map { |o| o.line_items.sum(&:unit_price) }.sum
    render json: {
      customer: @customer,
      orders: @recent_orders,
      total: @total_spent
    }
  end
end
