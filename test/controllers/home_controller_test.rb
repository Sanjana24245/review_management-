require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "home page shows business and feedback overview" do
    get root_url

    assert_response :success
    assert_select "h1", /Customer feedback/
    assert_select ".business-row", count: 2
    assert_select ".feedback-row", count: 2
  end
end
