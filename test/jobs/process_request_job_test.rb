require "test_helper"

class ProcessRequestJobTest < ActiveJob::TestCase
  test "marks request as completed on success" do
    request = Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    ExternalService.stub :call, true do
      ProcessRequestJob.perform_now(request.id)
    end
    assert_equal "completed", request.reload.status
  end

  test "marks request as failed on non-recoverable error" do
    request = Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    ExternalService.stub :call, ->(_) { raise NonRecoverableError.new("bad payload") } do
      ProcessRequestJob.perform_now(request.id)
    end
    assert_equal "failed", request.reload.status
  end

  test "retries on recoverable error" do
    request = Request.create!(external_id: "req_123", status: :pending, payload: "{}")
    ExternalService.stub :call, ->(_) { raise RecoverableError.new("timeout") } do
      assert_raises RecoverableError do
        ProcessRequestJob.perform_now(request.id)
      end
    end
    assert_equal "failed", request.reload.status
  end
end
