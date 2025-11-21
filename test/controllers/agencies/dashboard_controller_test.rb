require "test_helper"

class Agencies::DashboardControllerTest < ActionDispatch::IntegrationTest
  test "should get index" do
    get agencies_dashboard_index_url
    assert_response :success
  end
end
