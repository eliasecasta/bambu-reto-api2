# Seed a small set of customers and a few example orders. The seeds are
# idempotent: running `rails db:seed` multiple times will not create duplicate
# customers because we use `find_or_create_by!` keyed on email.
customers_data = [
  { name: "Acme Industries",            email: "facturas@acme.mx" },
  { name: "Tortillería El Sol",         email: "contabilidad@elsol.mx" },
  { name: "Constructora Norte",         email: "pagos@cnorte.mx" },
  { name: "Café Aurora",                email: "admin@aurora.cafe" },
  { name: "Servicios Médicos del Bajío", email: "facturacion@smb.mx" }
]

customers_data.each do |attrs|
  Customer.find_or_create_by!(email: attrs[:email]) do |c|
    c.name = attrs[:name]
  end
end

puts "Seeded #{Customer.count} customers."

# Create some example orders using the Orders::Create service to ensure
# totals and discount allocation logic are exercised the same way the
# application will in production.
puts "Creating example orders..."
customers = Customer.limit(3).to_a

orders_payloads = [
  {
    customer_id: customers[0].id,
    status: 'pending',
    discount_percentage: 10,
    line_items_attributes: [
      { description: 'Producto A', unit_price_cents: 1000, quantity: 2, discountable: true },
      { description: 'Servicio B', unit_price_cents: 500, quantity: 1, discountable: false }
    ]
  },
  {
    customer_id: customers[1].id,
    status: 'paid',
    discount_percentage: 5,
    line_items_attributes: [
      { description: 'Item X', unit_price_cents: 2500, quantity: 1, discountable: true }
    ]
  },
  {
    customer_id: customers[2].id,
    status: 'pending',
    discount_percentage: 0,
    line_items_attributes: [
      { description: 'Pack Y', unit_price_cents: 750, quantity: 3, discountable: true },
      { description: 'Item Z', unit_price_cents: 200, quantity: 5, discountable: false }
    ]
  }
]

orders_payloads.each do |payload|
  result = Orders::Create.new(payload).call
  if result.success?
    puts "Created order ##{result.order.id} for customer #{result.order.customer_id}"
  else
    puts "Failed to create order: #{result.errors.join(', ')}"
  end
end
