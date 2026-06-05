class OrderMailer < ApplicationMailer
  # Sends a notification when an order is created. The mailer expects
  # to receive `order_id` in the params: `OrderMailer.with(order_id: 1).order_created`
  def order_created
    @order = Order.find(params[:order_id])
    customer = Customer.find_by(id: @order.customer_id)
    # Use a fallback recipient to avoid raising if customer email missing.
    mail(to: (customer&.email || 'no-reply@example.com'), subject: "Orden recibida ##{@order.id}")
  end
end
