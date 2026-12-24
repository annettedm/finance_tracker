class UserStocksController < ApplicationController
  def create
    stock = Stock.check_db(params[:ticker])
    # byebug
    if stock.blank? || !current_user.stocks.include?(stock)
      stock = Stock.find_company(params[:ticker])
      stock.save
      @user_stock = UserStock.create(user: current_user, stock: stock)
      flash[:notice] = "#{stock.name} has been added to your portfolio."
      redirect_to my_portfolio_path
    else
      redirect_to my_portfolio_path
    end
  end

  def destroy
    stock = Stock.find(params[:id])
    user_stock = UserStock.where(user_id: current_user.id, stock_id: stock.id).first
    user_stock.destroy

    redirect_to my_portfolio_path,
                notice: "#{stock.name} has been removed from your portfolio.",
                status: :see_other
  end
end
