require "net/http"
require "json"

class FinnhubClient
  BASE_URL = "https://finnhub.io/api/v1".freeze

  def initialize(api_key: Rails.application.credentials.dig(:finnhub, :api_key))
    @api_key = api_key
  end

  def search_companies(query)
    get("/search", q: query)&.fetch("result", [])
  end

  def company(symbol)
    Rails.cache.fetch("finnhub/company/#{symbol}", expires_in: 1.hour) do
      profile = company_profile symbol
      pricing = quote symbol

      construct_stock(symbol, profile, pricing) if profile&.dig("ticker").present? && pricing
    end
  end

  def company_profile(symbol)
    get("/stock/profile2", symbol: symbol.upcase)
  end

  def quote(symbol)
    get("/quote", symbol: symbol.upcase)
  end

  private

  def get(path, params = {})
    uri = URI("#{BASE_URL}#{path}")
    uri.query = URI.encode_www_form(params)

    request = Net::HTTP::Get.new(uri)
    request["X-Finnhub-Token"] = @api_key

    response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true, open_timeout: 5, read_timeout: 5) do |http|
      http.request(request)
    end

    handle_response(response)
  rescue StandardError => e
    Rails.logger.error("Finnhub API Error: #{e.message}")
    nil
  end

  def handle_response(response)
    case response
    when Net::HTTPSuccess
      JSON.parse(response.body)
    when Net::HTTPTooManyRequests
      Rails.logger.warn("Finnhub rate limit exceeded (HTTP 429)")
      nil
    else
      Rails.logger.error("Finnhub HTTP #{response.code}: #{response.body}")
      nil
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
    Rails.logger.error("Finnhub matching Stock Error for #{symbol}: #{e.message}")
    nil
  end
end
