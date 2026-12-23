require "test_helper"

class HomeControllerTest < ActionDispatch::IntegrationTest
  test "workspace redirects signed-out visitors to sign in" do
    get root_url

    assert_redirected_to new_user_session_path
  end
end
