class CreateStocks < ActiveRecord::Migration[8.1]
  def change
    create_table :stocks do |t|
      t.string :name
      t.string :ticker
      t.string :country
      t.string :currency
      t.string :exchange_platform
      t.date :ipo_date
      t.decimal :market_capitalization
      t.string :industry
      t.string :web_url
      t.decimal :share_outstanding
      t.decimal :share_floating
      t.decimal :price_current
      t.decimal :price_open
      t.decimal :price_day_high
      t.decimal :price_day_low

      t.timestamps
    end
  end
end
