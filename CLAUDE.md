# Email Agent

Daily email processor that reads inbox, prioritizes, drafts responses, and sends WhatsApp summary.

## Business Info
- Name: אברהם יצחק מאיר
- Brand: AVIZ

## Workflow

1. **Read inbox** - Fetch unread emails from last 24h via /gmail skill
2. **Analyze & prioritize** - Score each email (0-100)
3. **Draft responses** - Create drafts for high-priority emails needing action
4. **WhatsApp summary** - Send digest via /whatsapp skill to 972503973736

## Priority Scoring (0-100)

### Sender Score (+40 max)
| Sender Type | Points |
|-------------|--------|
| VIP contacts (add below) | +40 |
| Clients/partners | +30 |
| Team/colleagues | +20 |
| Newsletter/marketing | +5 |
| Unknown | +10 |

### Subject Keywords (+30 max)
| Keyword | Points |
|---------|--------|
| urgent, URGENT, asap, ASAP | +30 |
| action required, decision, approve | +25 |
| deadline, due, by EOD | +20 |
| invoice, payment, contract | +20 |
| meeting, call, sync | +15 |
| fyi, update, newsletter | +5 |

### Content Signals (+20 max)
| Signal | Points |
|--------|--------|
| Asks for specific action | +20 |
| Contains question | +15 |
| Mentions deadline | +15 |
| Long detailed email | +10 |

### Recency (+10 max)
| Age | Points |
|-----|--------|
| Last 2 hours | +10 |
| Last 6 hours | +7 |
| Last 12 hours | +5 |
| Older | +0 |

## Priority Levels

| Score | Level | Action |
|-------|-------|--------|
| 75-100 | URGENT | Draft response immediately, highlight in summary |
| 50-74 | HIGH | Draft response, include in summary |
| 25-49 | MEDIUM | Include in summary, no draft |
| 0-24 | LOW | Skip or batch summary |

## VIP Contacts (edit this list)

```
# Format: email | name | notes
# Example:
# boss@company.com | CEO | Always urgent
# client@big.co | Main Client | High priority
```

## Auto-Ignore Patterns

Skip these entirely (don't include in summary):
- `noreply@*` - automated systems
- `*@linkedin.com` - social notifications
- `*@github.com` - code notifications (unless PR review request)
- Subjects containing: "unsubscribe", "promotional", "newsletter"

## Draft Response Templates

### Decision Request
```
Hi [Name],

Thanks for reaching out. Regarding [topic]:

[Decision/Response]

Let me know if you need anything else.

Best,
אברהם יצחק מאיר
AVIZ
```

### Meeting Request
```
Hi [Name],

Happy to meet. Here are some available times:
- [Option 1]
- [Option 2]

Let me know what works.

Best,
אברהם יצחק מאיר
AVIZ
```

### Information Request
```
Hi [Name],

Here's the information you requested:

[Details]

Let me know if you need anything else.

Best,
אברהם יצחק מאיר
AVIZ
```

## WhatsApp Summary Format

```
INBOX - [Date]

Processed: X | Urgent: X | Drafts: X

URGENT
- [Sender]: [Subject] - [Action needed]

TODAY
- [Sender]: [Subject]

DRAFTS CREATED
- Re: [Subject] to [recipient]

---
Review drafts at Gmail
```

## Safety Rules

- NEVER send emails automatically - only create drafts
- NEVER delete or archive emails
- NEVER forward emails
- Log all actions to ./logs/daily.log
