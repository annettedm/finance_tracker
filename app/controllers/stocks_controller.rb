class StocksController < ApplicationController
  def index
    @symbol = params[:symbol]&.strip&.upcase.presence || "AAPL"
    client = FinnhubClient.new

    if params[:query].present?
      @search_results = client.search_companies(params[:query])
    end

    @company = client.company @symbol
  end
end
