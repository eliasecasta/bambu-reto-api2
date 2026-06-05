module Orders
  class Create
    # Result struct returned by the service.
    # - success? (Boolean) indicates whether creation succeeded
    # - order (Order) the persisted order when successful
    # - errors (Array) list of error messages when failed
    Result = Struct.new(:success?, :order, :errors)

    # Initialize the service with a params hash. Expected shape (example):
    # {
    #   customer_id: 1,
    #   status: 'pending',
    #   discount_percentage: 10,
    #   line_items_attributes: [ { description: 'X', unit_price_cents: 100, quantity: 1, discountable: true } ]
    # }
    def initialize(params)
      @params = params.deep_symbolize_keys
    end

    def call
      # High level flow: build an in-memory Order and its LineItems,
      # compute subtotal/discount/total values in cents, then persist
      # inside a DB transaction and enqueue notification mail.
      build_order
      calculate_totals
      persist
    end

    private

    def build_order
      # Build a non-persisted Order object from params and attach
      # nested LineItem objects. We remove `line_items_attributes`
      # from @params to avoid mass-assignment issues with AR.
      li_attrs = @params.delete(:line_items_attributes) || []
      @order = Order.new(@params)
      li_attrs.each do |attrs|
        @order.line_items.build(attrs)
      end
    end

    def calculate_totals
      # Calculate per-line subtotals and prepare discount fields.
      # All money values are handled in integer cents to avoid
      # floating point rounding issues.
      @order.line_items.each do |li|
        li.subtotal_cents = li.unit_price_cents.to_i * li.quantity.to_i
        li.discount_cents = 0
        li.total_cents = li.subtotal_cents
      end

      # Only apply discount to items that are `discountable`.
      discountable = @order.line_items.select { |li| li.discountable }
      discountable_subtotal = discountable.sum(&:subtotal_cents)

      # Compute the total discount (in cents) based on discount_percentage.
      total_discount = if discountable_subtotal > 0 && @order.discount_percentage.to_i > 0
        (discountable_subtotal * @order.discount_percentage.to_i) / 100
      else
        0
      end

      # Distribute total_discount proportionally among discountable items.
      # Use floor allocation + remainder distribution to ensure sum of
      # allocated cents equals total_discount (no cent lost).
      if total_discount > 0 && discountable_subtotal > 0
        allocations = discountable.map do |li|
          exact = li.subtotal_cents * total_discount.to_f / discountable_subtotal.to_f
          { li: li, floor: exact.floor, rem: exact - exact.floor }
        end

        allocated = allocations.sum { |a| a[:floor] }
        remainder = total_discount - allocated

        # Give extra cent(s) to items with largest fractional remainder.
        allocations.sort_by! { |a| -a[:rem] }
        allocations.each_with_index do |a, idx|
          alloc = a[:floor] + (idx < remainder ? 1 : 0)
          a[:li].discount_cents = alloc
          a[:li].total_cents = a[:li].subtotal_cents - alloc
        end
      end

      # Final order totals aggregated from line items.
      @order.subtotal_cents = @order.line_items.sum(&:subtotal_cents)
      @order.discount_cents = @order.line_items.sum(&:discount_cents)
      @order.total_cents = @order.subtotal_cents - @order.discount_cents
    end

    def persist
      # Persist the order and its line items inside a transaction.
      # We validate first; on success we save! and enqueue an async mail
      # delivery so the HTTP response is not delayed by external services.
      saved = nil
      Order.transaction do
        if @order.valid?
          @order.save!
          # enqueue mail after commit so HTTP response is fast
          OrderMailer.with(order_id: @order.id).order_created.deliver_later
          saved = true
        else
          saved = false
          # Rollback to avoid partial persistence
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
