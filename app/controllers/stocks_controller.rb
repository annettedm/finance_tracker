class StocksController < ApplicationController
  def search_stocks
    @symbol = params[:symbol]&.strip&.upcase

    @company = Stock.find_company(@symbol) if @symbol


    flash.now[:alert] = "Please enter a company name or a ticker." unless @symbol.present?

    render "users/my_portfolio"
  end
end
