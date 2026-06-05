module Orders
  class Query
    # Query object to encapsulate listing/filtering of orders.
    # Accepts an optional starting relation and a params hash.
    # Supported filter params: :customer_id, :status
    def initialize(relation: Order.all, params: {})
      @relation = relation
      @params = params
    end

    # Returns an ActiveRecord::Relation with applied includes, order and filters.
    def call
      rel = @relation.includes(:line_items).order(created_at: :desc)
      rel = rel.where(customer_id: @params[:customer_id]) if @params[:customer_id].present?
      rel = rel.where(status: @params[:status]) if @params[:status].present?
      rel
    end
  end
end
