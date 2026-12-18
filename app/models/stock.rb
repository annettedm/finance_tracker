class Stock < ApplicationRecord
  validates :ticker, presence: true, uniqueness: { case_sensitive: false }

  before_save { self.ticker = ticker.upcase.strip }

  def self.find_company(symbol)
    FinnhubClient.new.company(symbol)
  end

  def self.search_companies(query)
    FinnhubClient.new.search_companies query
  end
end
