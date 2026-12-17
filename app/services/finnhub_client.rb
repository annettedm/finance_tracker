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
end
