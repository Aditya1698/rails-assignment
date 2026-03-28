class ProcessRequestJob < ApplicationJob
  queue_as :default

  def perform(request_id)
    request = Request.lock.find(request_id)
    Rails.logger.info("Starting job for request_id=#{request.id}, status=#{request.status}")

    return if request.completed? || request.processing?

    request.update!(status: :processing)
    Rails.logger.info("Request #{request.external_id} marked as processing")

    begin
      ExternalService.call(request.payload)
      request.update!(status: :completed)
      Rails.logger.info("Request #{request.external_id} completed successfully")
    rescue RecoverableError => e
      request.update!(status: :failed, error_message: e.message)
      Rails.logger.error("Recoverable error for request #{request.external_id}: #{e.message}")
      raise e # triggers retry
    rescue NonRecoverableError => e
      request.update!(status: :failed, error_message: e.message)
      Rails.logger.error("Non-recoverable error for request #{request.external_id}: #{e.message}")
    end
  end
end