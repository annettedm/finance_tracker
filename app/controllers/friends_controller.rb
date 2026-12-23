class FriendsController < ApplicationController
  def index
    @friends = current_user.friends.includes(:stocks)
  end
end
