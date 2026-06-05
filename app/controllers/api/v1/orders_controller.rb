class Api::V1::OrdersController < ApplicationController
  def index
    @order = Order.all
    render json: @order
  end
end
