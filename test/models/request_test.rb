require "test_helper"

class RequestTest < ActiveSupport::TestCase
  test "valid with unique external_id" do
    request = Request.new(external_id: "req_123", status: :pending, payload: "{}")
    assert request.valid?
  end

  test "invalid without external_id" do
    request = Request.new(status: :pending, payload: "{}")
    assert_not request.valid?
  end

  test "enforces uniqueness of external_id" do
    Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    duplicate = Request.new(external_id: "req_123", status: :pending, payload: "{}")
    assert_not duplicate.valid?
  end
end
