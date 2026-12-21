class Stock < ApplicationRecord
  has_many :user_stocks
  has_many :users, through: :user_stocks

  validates :ticker, presence: true, uniqueness: { case_sensitive: false }
  validates :name, presence: true

  before_save { self.ticker = ticker.upcase.strip }

  def self.find_company(symbol)
    FinnhubClient.new.company(symbol)
  end

  def self.search_companies(query)
    FinnhubClient.new.search_companies query
  end
end
