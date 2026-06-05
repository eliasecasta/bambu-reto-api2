class Api::V1::OrdersController < ApplicationController
  begin
    require 'pagy/backend'
  rescue LoadError
    Rails.logger.warn "Pagy::Backend not available"
  end

  include Pagy::Backend if defined?(Pagy::Backend)

  def create
    service = Orders::Create.new(order_params.to_h)
    result = service.call

    if result.success?
      render json: { data: order_payload(result.order) }, status: :created
    else
      render json: { errors: result.errors }, status: :unprocessable_entity
    end
  end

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

  def order_params
    params.require(:order).permit(:customer_id, :status, :discount_percentage, line_items_attributes: [:description, :unit_price_cents, :quantity, :discountable])
  end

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

  def pagy_meta(pagy)
    { page: pagy.page, items: pagy.items, pages: pagy.pages, total: pagy.count }
  end
end
