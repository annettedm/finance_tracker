class StocksController < ApplicationController
  def index
    @symbol = params[:symbol]&.strip&.upcase
    @query = params[:query]&.strip

    if @symbol.present?
      @company = Stock.find_company(@symbol)
    elsif @query.present?
      @search_results = Stock.search_companies(@query)
    end
  end

  def search_stocks
    @symbol = params[:symbol]&.strip&.upcase
    @query = params[:query]&.strip


    if @symbol.blank?
      flash.now[:alert] = "Please enter a company name or a ticker."
    else
      @company = Stock.find_company(@symbol)
    end
    @tracked_stocks = current_user.stocks

    render "users/my_portfolio"
  end
end
