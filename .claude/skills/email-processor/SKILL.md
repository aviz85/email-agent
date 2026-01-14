---
name: email-processor
description: "Process daily emails: read inbox, analyze priority, draft responses, send WhatsApp summary. Use when running daily email agent or when user asks to 'process emails', 'check inbox', 'email summary'."
---

# Email Processor

Daily email processing agent. Reads inbox, analyzes priority, creates drafts, sends WhatsApp summary.

## Execution Steps

### Step 1: Fetch Emails

```bash
URL="https://script.google.com/macros/s/AKfycbw1Phd9psfSBg7aawtmtbH46p76J9Im4AotGuJFY6bjrW85WhDSKa6Hw5JuSoFKvUh-/exec"
TOKEN="0baed439f142488e45957b21a65c5626"

# Get last 24h unread emails
curl -sL "$URL?token=$TOKEN&action=inbox&hours=24&maxResults=50"
```

Parse the JSON response to get list of emails.

### Step 2: Analyze Each Email

For each email, calculate priority score using rules from CLAUDE.md:
1. Check sender against VIP list (+40)
2. Scan subject for keywords (+30)
3. Analyze body for action requests (+20)
4. Factor in recency (+10)

Create JSON summary:
```json
{
  "id": "msg_id",
  "from": "sender@email.com",
  "subject": "Email Subject",
  "score": 75,
  "level": "URGENT",
  "needs_response": true,
  "action_type": "decision",
  "summary": "One line summary"
}
```

### Step 3: Draft Responses (score >= 50)

For HIGH and URGENT emails needing response:

```bash
# URL encode the response body
BODY=$(python3 -c "import urllib.parse; print(urllib.parse.quote('''$RESPONSE_TEXT'''))")

curl -sL "$URL?token=$TOKEN&action=draft&to=$RECIPIENT&subject=$SUBJECT&body=$BODY&replyTo=$MESSAGE_ID"
```

Use templates from CLAUDE.md based on action_type.

### Step 4: Send WhatsApp Summary

Build summary following format in CLAUDE.md, then send via WAHA:

```bash
# Send via WAHA (local Docker)
curl -s -X POST "http://localhost:3001/api/sendText" \
  -H "X-Api-Key: myapikey" \
  -H "Content-Type: application/json" \
  -d "{\"session\":\"default\",\"chatId\":\"972503973736@c.us\",\"text\":\"$SUMMARY\"}"
```

**Note:** Escape special characters in $SUMMARY (quotes, newlines).

### Step 5: Log Results

Append to ./logs/daily.log:
```
=== [DATE] ===
Processed: X emails
Urgent: X
High: X
Drafts created: X
Summary sent to WhatsApp
```

## Output Format

Return structured summary:
```json
{
  "date": "2026-01-14",
  "processed": 25,
  "urgent": 2,
  "high": 5,
  "drafts_created": 3,
  "whatsapp_sent": true,
  "emails": [
    { "from": "...", "subject": "...", "score": 85, "level": "URGENT" }
  ]
}
```

## Error Handling

- If Gmail API fails: Log error, retry once, then report in WhatsApp
- If WhatsApp fails: Log error, don't block execution
- If no emails: Send "No new emails" message
