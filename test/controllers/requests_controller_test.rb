require "test_helper"

class RequestsControllerTest < ActionDispatch::IntegrationTest
  test "should create request and enqueue job" do
    assert_difference("Request.count", 1) do
      post requests_url, params: { external_id: "req_123", payload: { action: "test" } }
    end
    assert_response :accepted
  end

  test "should return conflict for duplicate request" do
    Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    post requests_url, params: { external_id: "req_123", payload: { action: "test" } }
    assert_response :conflict
  end

  test "should return bad request for missing external_id" do
    post requests_url, params: { payload: { action: "test" } }
    assert_response :bad_request
  end

  test "should cancel request" do
    request = Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    post cancel_request_url(request)
    assert_response :ok
    assert_equal "cancelled", request.reload.status
  end
end
