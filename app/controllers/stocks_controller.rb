class StocksController < ApplicationController
  def search_stocks
    @symbol = params[:symbol]&.strip&.upcase
    @query = params[:query]&.strip&.upcase


    @search_results = Stock.search_companies(@query) if params[:query].present?

    @company = Stock.find_company(@symbol) if @symbol

    render "users/my_portfolio"
  end
end
