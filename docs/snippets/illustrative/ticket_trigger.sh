# Illustrative: shows the shape of the call. Replace the placeholders for your project.

curl -X POST "$K9O_BASE_URL/@$K9O_PROJECT/functions/support-ticket-triage-workflow_ticket_trigger/invoke" \
  -H "Authorization: Bearer $K9O_API_KEY" \
  -H "Content-Type: application/json" \
  -d '{
  "payload": {
    "eventType": "ticket.created",
    "payload": {},
    "receivedAt": "<received-at>"
  }
}'
