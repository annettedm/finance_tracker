class User < ApplicationRecord
  has_many :user_stocks
  has_many :stocks, through: :user_stocks
  has_many :friendships
  has_many :friends, through: :friendships
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable

  def stock_tracked?(ticker)
    stock = Stock.check_db(ticker)
    return false unless stock

    stocks.include?(stock)
  end

  def under_stocks_limit?
    stocks.size < 10
  end

  def can_track_stock?(ticker)
    under_stocks_limit? && !stock_tracked?(ticker)
  end

  def full_name
    if first_name || last_name
      "#{first_name} #{last_name}"
    else
      "Anonymous"
    end
  end
end
