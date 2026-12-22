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

    if @symbol.blank?
      flash.now[:alert] = "Please enter a company name or a ticker."
    else
      @company = Stock.find_company(@symbol)
    end

    @tracked_stocks = current_user.stocks

    render "users/my_portfolio"
  end

  def add_stocks
    symbol = stock_params[:symbol]&.strip&.upcase

    if symbol.blank?
      flash.now[:alert] = "Please enter a ticker symbol."
      return render "users/my_portfolio"
    end

    stock = Stock.find_company(symbol)

    if stock.nil?
      flash.now[:alert] = "Unable to find company for #{symbol}."
      return render "users/my_portfolio"
    end

    if stock.new_record? && !stock.save
      flash.now[:alert] = "Unable to add #{symbol} to your portfolio."
      return render "users/my_portfolio"
    end

    if current_user.stocks.include?(stock)
      flash.now[:notice] = "#{stock.name} is already in your portfolio."
    else
      current_user.stocks << stock
      flash.now[:notice] = "#{stock.name} has been added to your portfolio."
    end

    render "users/my_portfolio"
  end

  private

  def stock_params
    params.permit(:symbol)
  end
end
