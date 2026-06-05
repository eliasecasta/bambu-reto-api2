class Api::V1::OrdersController < ApplicationController
  # API controller for orders. This controller is intentionally thin and
  # delegates business logic to service/query objects:
  # - `Orders::Create` for creating orders
  # - `Orders::Query` for listing and filtering orders

  # Attempt to require Pagy backend; if not available we log and fallback
  # to a simple limit/offset pagination implementation in `index`.
  begin
    require 'pagy/backend'
  rescue LoadError
    Rails.logger.warn "Pagy::Backend not available"
  end

  include Pagy::Backend if defined?(Pagy::Backend)

  # POST /api/v1/orders
  # Expects an `order` payload with nested `line_items_attributes`.
  # Returns created order payload on success or validation errors.
  def create
    service = Orders::Create.new(order_params.to_h)
    result = service.call

    if result.success?
      render json: { data: order_payload(result.order) }, status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

  # GET /api/v1/orders
  # Uses Pagy when available; otherwise falls back to limit/offset.
  # Supports query params: `page`, `limit`, `customer_id`, `status`.
  def index
    query = Orders::Query.new(params: params)
    if respond_to?(:pagy)
      pagy_obj, orders = pagy(query.call)
      render json: { meta: pagy_meta(pagy_obj), data: orders.map { |o| order_payload(o) } }
    else
      limit = (params[:limit] || 25).to_i
      page = [params[:page].to_i, 1].max
      rel = query.call
      total = rel.count
      orders = rel.limit(limit).offset((page - 1) * limit)
      meta = { page: page, items: limit, pages: (total.to_f / limit).ceil, total: total }
      render json: { meta: meta, data: orders.map { |o| order_payload(o) } }
    end
  end

  private

  # Strong params for order creation. Only allow the fields required by
  # the service object. `line_items_attributes` accepts an array of items.
  def order_params
    params.require(:order).permit(:customer_id, :status, :discount_percentage, line_items_attributes: [:description, :unit_price_cents, :quantity, :discountable])
  end

  # Build JSON-serializable payload for a single order.
  def order_payload(o)
    {
      id: o.id,
      customer_id: o.customer_id,
      status: o.status,
      discount_percentage: o.discount_percentage,
      subtotal_cents: o.subtotal_cents,
      discount_cents: o.discount_cents,
      total_cents: o.total_cents,
      line_items: o.line_items.map { |li|
        {
          id: li.id,
          description: li.description,
          unit_price_cents: li.unit_price_cents,
          quantity: li.quantity,
          discountable: li.discountable,
          subtotal_cents: li.subtotal_cents,
          discount_cents: li.discount_cents,
          total_cents: li.total_cents
        }
      }
    }
  end

  # Convert Pagy object into a simple meta hash for API responses.
  def pagy_meta(pagy)
    { page: pagy.page, items: pagy.items, pages: pagy.pages, total: pagy.count }
  end
end
