class CreateLineItems < ActiveRecord::Migration[8.1]
  def change
    create_table :line_items do |t|
      t.references :order, null: false, foreign_key: true
      t.string :description
      t.bigint :unit_price_cents
      t.integer :quantity
      t.boolean :discountable
      t.bigint :subtotal_cents
      t.bigint :discount_cents
      t.bigint :total_cents

      t.timestamps
    end
  end
end
