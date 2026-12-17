class StocksController < ApplicationController
  def index
    @symbol = params[:symbol]&.strip&.upcase.presence || "AAPL"
    client = FinnhubClient.new

    if params[:query].present?
      @search_results = client.search_companies(params[:query])
    end

    @profile = Rails.cache.fetch("finnhub/profile/#{@symbol}", expires_in: 1.hour) do
      client.company_profile(@symbol)
    end

    @quote = Rails.cache.fetch("finnhub/quote/#{@symbol}", expires_in: 1.minute) do
      client.quote(@symbol)
    end
  end
end
