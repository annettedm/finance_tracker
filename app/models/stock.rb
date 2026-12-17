class Stock < ApplicationRecord
  validates :ticker, presence: true, uniqueness: { case_sensitive: false }

  before_save { self.ticker = ticker.upcase.strip }
end
