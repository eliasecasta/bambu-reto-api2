Customer.create!([
  { name: "Acme Industries",            email: "facturas@acme.mx" },
  { name: "Tortillería El Sol",         email: "contabilidad@elsol.mx" },
  { name: "Constructora Norte",         email: "pagos@cnorte.mx" },
  { name: "Café Aurora",                email: "admin@aurora.cafe" },
  { name: "Servicios Médicos del Bajío", email: "facturacion@smb.mx" }
])

puts "Seeded #{Customer.count} customers."
