class RequestsController < ApplicationController
  def create
    Rails.logger.info("Received request with external_id=#{params[:external_id]}")

    request = Request.find_or_initialize_by(external_id: params[:external_id])
    if request.new_record?
      request.payload = params[:payload]
      request.status = :pending
      request.save!
      Rails.logger.info("Request #{request.external_id} persisted with status=pending")
      ProcessRequestJob.perform_later(request.id)
      render json: { message: "Accepted" }, status: :accepted
    else
      Rails.logger.warn("Duplicate request detected for external_id=#{request.external_id}")
      render json: { error: "Duplicate request" }, status: :conflict
    end
  end
end
  