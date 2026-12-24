class Stock < ApplicationRecord
  has_many :user_stocks
  has_many :users, through: :user_stocks

  validates :ticker, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true

  before_save { self.ticker = ticker.upcase.strip }

  def self.find_company(symbol)
    new.send(:company, symbol)
  end

  def self.search_companies(query)
    FinnhubClient.new.search_companies query
  end

  def self.check_db(symbol)
    where(ticker: symbol).first
  end

  private

  def company(symbol)
    client = FinnhubClient.new

    Rails.cache.fetch("finnhub/company_profile/#{symbol}", expires_in: 1.hour) do
      profile = client.company_profile(symbol)
      pricing = client.quote(symbol)

      construct_stock(symbol, profile, pricing) if profile&.dig("ticker").present? && pricing
    end
  end

  def construct_stock(symbol, profile, pricing)
    stock = Stock.find_or_initialize_by(ticker: symbol.upcase)
    stock.assign_attributes(
      ticker: profile["ticker"],
      name: profile["name"],
      country: profile["country"],
      currency: profile["currency"],
      exchange_platform: profile["exchange"],
      ipo_date: profile["ipo"],
      market_capitalization: profile["marketCapitalization"],
      industry: profile["finnhubIndustry"],
      web_url: profile["weburl"],
      share_outstanding: profile["shareOutstanding"],
      share_floating: profile["floatingShare"],
      price_current: pricing["c"],
      price_open: pricing["o"],
      price_day_high: pricing["h"],
      price_day_low: pricing["l"]
    )

    stock

  rescue StandardError => e
    Rails.logger.error("Stock construsting from Finnhubb error for #{symbol}: #{e.message}")
    nil
  end
end
