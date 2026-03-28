class Request < ApplicationRecord
  validates :external_id, presence: true, uniqueness: true
  enum status: { pending: 0, processing: 1, completed: 2, failed: 3, cancelled: 4 }
end
