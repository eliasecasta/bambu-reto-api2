module Orders
  class Create
    Result = Struct.new(:success?, :order, :errors)

    def initialize(params)
      @params = params.deep_symbolize_keys
    end

    def call
      build_order
      calculate_totals
      persist
    end

    private

    def build_order
      li_attrs = @params.delete(:line_items_attributes) || []
      @order = Order.new(@params)
      li_attrs.each do |attrs|
        @order.line_items.build(attrs)
      end
    end

    def calculate_totals
      @order.line_items.each do |li|
        li.subtotal_cents = li.unit_price_cents.to_i * li.quantity.to_i
        li.discount_cents = 0
        li.total_cents = li.subtotal_cents
      end

      discountable = @order.line_items.select { |li| li.discountable }
      discountable_subtotal = discountable.sum(&:subtotal_cents)

      total_discount = if discountable_subtotal > 0 && @order.discount_percentage.to_i > 0
        (discountable_subtotal * @order.discount_percentage.to_i) / 100
      else
        0
      end

      if total_discount > 0 && discountable_subtotal > 0
        allocations = discountable.map do |li|
          exact = li.subtotal_cents * total_discount.to_f / discountable_subtotal.to_f
          { li: li, floor: exact.floor, rem: exact - exact.floor }
        end

        allocated = allocations.sum { |a| a[:floor] }
        remainder = total_discount - allocated

        allocations.sort_by! { |a| -a[:rem] }
        allocations.each_with_index do |a, idx|
          alloc = a[:floor] + (idx < remainder ? 1 : 0)
          a[:li].discount_cents = alloc
          a[:li].total_cents = a[:li].subtotal_cents - alloc
        end
      end

      @order.subtotal_cents = @order.line_items.sum(&:subtotal_cents)
      @order.discount_cents = @order.line_items.sum(&:discount_cents)
      @order.total_cents = @order.subtotal_cents - @order.discount_cents
    end

    def persist
      saved = nil
      Order.transaction do
        if @order.valid?
          @order.save!
          # enqueue mail after commit so HTTP response is fast
          OrderMailer.with(order_id: @order.id).order_created.deliver_later
          saved = true
        else
          saved = false
          raise ActiveRecord::Rollback
        end
      end

      if saved
        Result.new(true, @order, nil)
      else
        Result.new(false, nil, @order.errors.full_messages)
      end
    end
  end
end
