module Orders
  class Query
    def initialize(relation: Order.all, params: {})
      @relation = relation
      @params = params
    end

    def call
      rel = @relation.includes(:line_items).order(created_at: :desc)
      rel = rel.where(customer_id: @params[:customer_id]) if @params[:customer_id].present?
      rel = rel.where(status: @params[:status]) if @params[:status].present?
      rel
    end
  end
end
