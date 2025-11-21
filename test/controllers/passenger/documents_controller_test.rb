require "test_helper"

class Passenger::DocumentsControllerTest < ActionDispatch::IntegrationTest
  test "should get new" do
    get passenger_documents_new_url
    assert_response :success
  end

  test "should get create" do
    get passenger_documents_create_url
    assert_response :success
  end

  test "should get show" do
    get passenger_documents_show_url
    assert_response :success
  end

  test "should get destroy" do
    get passenger_documents_destroy_url
    assert_response :success
  end
end
