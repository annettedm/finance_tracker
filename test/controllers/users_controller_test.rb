require "test_helper"

class UsersControllerTest < ActionDispatch::IntegrationTest
  setup do
    sign_in users(:one)
  end
  test "should get my_portfolio" do
    get my_portfolio_url
    assert_response :success
  end
end
