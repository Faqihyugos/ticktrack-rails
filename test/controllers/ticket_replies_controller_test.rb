require "test_helper"

class TicketRepliesControllerTest < ActionDispatch::IntegrationTest
  test "should get create" do
    get ticket_replies_create_url
    assert_response :success
  end

  test "should get destroy" do
    get ticket_replies_destroy_url
    assert_response :success
  end
end
