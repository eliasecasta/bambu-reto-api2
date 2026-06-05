class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.integer :customer_id
      t.string :status
      t.integer :discount_percentage
      t.bigint :subtotal_cents
      t.bigint :discount_cents
      t.bigint :total_cents

      t.timestamps
    end
  end
end
