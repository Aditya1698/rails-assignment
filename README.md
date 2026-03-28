# README

Rails Assignment – AI-Assisted Build
📌 Overview
This project implements a backend service in Ruby on Rails designed to handle real-world scenarios such as retries, failures, duplicate requests, and concurrency. The service exposes a REST API, processes requests via background jobs, and persists data with robust idempotency and error handling.



🚀 Features
REST API endpoint (POST /requests)

Background job processing (ActiveJob + Sidekiq)

Idempotency via unique external request ID

Robust retry logic with recoverable vs non-recoverable error handling

Concurrency protection using DB locks

Cancellation support

Structured logging for observability

Clear API responses (200, 201, 202, 400, 409, 500)


🗄 Database Design
Table: requests

id (PK)

external_id (unique, idempotency key)

status (pending, processing, completed, failed, cancelled)

payload (stored as text in SQLite)

error_message (nullable)

created_at, updated_at

👉 A unique index on external_id ensures duplicate requests are rejected at the DB level.


🔄 Processing Flow
API receives request → validates input.

Persist request with status pending.

Enqueue background job for processing.

Job execution:

Locks record to prevent race conditions.

Updates status to processing.

Calls downstream service.

Updates status to completed or failed.

Retries only if error is recoverable.


⚡ Edge Case Handling
Duplicate requests → 409 Conflict returned, DB constraint prevents reprocessing.

Retry duplication → Job checks status before processing; skips if already completed or processing.

Downstream failure → Retries on recoverable errors (e.g., timeouts), skips on non-recoverable (e.g., invalid payload).

User cancellation → Status set to cancelled; job exits early if cancelled.

Concurrency/race conditions → DB row locking ensures only one worker processes a request.

Slow processing → Status updated to processing immediately; monitoring can detect stuck jobs.

Data corruption → Payload validation; corrupted data marked as failed.

When NOT to retry → Non-recoverable errors, duplicates, cancellations.



📡 Example API Usage
1. Create Request

curl -X POST http://localhost:3000/requests \
  -H "Content-Type: application/json" \
  -d '{
    "external_id": "req_12345",
    "payload": { "action": "process_order", "order_id": 987 }
  }'

Response:
{ "message": "Accepted" }
Status: 202 Accepted



2. Duplicate Request
curl -X POST http://localhost:3000/requests \
  -H "Content-Type: application/json" \
  -d '{
    "external_id": "req_12345",
    "payload": { "action": "process_order", "order_id": 987 }
  }'

Response:
{ "error": "Duplicate request" }
Status: 409 Conflict



3. Cancel Request
curl -X POST http://localhost:3000/requests/1/cancel

Response:
{ "message": "Cancelled" }
Status: 200 OK


4. Bad Request
curl -X POST http://localhost:3000/requests \
  -H "Content-Type: application/json" \
  -d '{ "payload": { "action": "process_order" } }'

Response:
{ "error": "Bad Request" }
Status: 400 Bad Request


📝 Logging & Monitoring
Lifecycle logging: received → queued → processing → completed/failed.

Error messages stored in DB for debugging.

Logs include external_id for correlation.

Extendable to metrics systems (Prometheus/NewRelic).





















