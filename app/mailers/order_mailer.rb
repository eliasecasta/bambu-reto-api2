class OrderMailer < ApplicationMailer
  def order_created
    @order = Order.find(params[:order_id])
    customer = Customer.find_by(id: @order.customer_id)
    mail(to: (customer&.email || 'no-reply@example.com'), subject: "Orden recibida ##{@order.id}")
  end
end
