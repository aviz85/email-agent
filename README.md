# Email Agent

An intelligent email processing agent powered by Claude Code that reads your Gmail inbox, analyzes and prioritizes emails, creates draft responses, and sends you a daily WhatsApp summary.

## Features

- **Smart Email Analysis** - Automatically scores and prioritizes emails (0-100)
- **Draft Responses** - Creates Gmail drafts for urgent/high-priority emails
- **WhatsApp Summary** - Sends daily digest to your phone
- **VIP Contacts** - Configurable priority contacts list
- **Auto-Ignore** - Filters out newsletters, notifications, and spam
- **Daily Automation** - Runs automatically at 7:00 AM via launchd

## Architecture

```
┌─────────────────┐     ┌─────────────────┐     ┌─────────────────┐
│                 │     │                 │     │                 │
│   Gmail API     │────▶│  Claude Code    │────▶│     WAHA        │
│ (Google Script) │     │  (Email Agent)  │     │   (WhatsApp)    │
│                 │     │                 │     │                 │
└─────────────────┘     └─────────────────┘     └─────────────────┘
        │                       │                       │
        ▼                       ▼                       ▼
   Read Inbox            Analyze & Draft          Send Summary
   Create Drafts         Priority Scoring         to Your Phone
```

## Prerequisites

- **macOS** (tested on macOS 14+)
- **Docker Desktop** - For WAHA WhatsApp API
- **Claude Code CLI** - `npm install -g @anthropic-ai/claude-code`
- **Node.js 20+** - For clasp deployment
- **Google Account** - For Gmail API access

## Installation

### 1. Clone the Repository

```bash
git clone https://github.com/aviz/email-agent.git
cd email-agent
```

### 2. Deploy Gmail API

The Gmail API runs as a Google Apps Script web app.

```bash
# Install clasp (Google Apps Script CLI)
npm install -g @google/clasp

# Login to Google
clasp login

# Navigate to Gmail scripts
cd ~/.claude/skills/gmail/scripts

# Create and deploy
clasp create --title "Gmail API"
clasp push --force
clasp deploy --description "Gmail API v2"

# Copy the deployment URL and update config
clasp deployments
```

Update the URL in `~/.claude/skills/gmail/SKILL.md` and `~/.claude/skills/email-processor/config.sh`.

### 3. Setup WAHA (WhatsApp)

```bash
# Run WAHA container with persistent config
docker run -d --name waha -p 3001:3000 \
  -e WHATSAPP_API_KEY=your_secure_api_key \
  -e WAHA_DASHBOARD_USERNAME=admin \
  -e WAHA_DASHBOARD_PASSWORD=your_secure_password \
  -e WHATSAPP_DEFAULT_ENGINE=NOWEB \
  -e WHATSAPP_RESTART_ALL_SESSIONS=true \
  -e WHATSAPP_START_SESSION=default \
  -v waha-sessions:/app/.sessions \
  --restart unless-stopped \
  devlikeapro/waha

# Open dashboard and scan QR code
open http://localhost:3001/dashboard
```

Login with your credentials, then scan the QR code with WhatsApp (Settings → Linked Devices → Link a Device).

### 4. Configure Credentials

```bash
# Copy example config
cp ~/.claude/skills/email-processor/config.example.sh ~/.claude/skills/email-processor/config.sh

# Edit with your values
nano ~/.claude/skills/email-processor/config.sh
```

```bash
# Gmail API
export GMAIL_URL="https://script.google.com/macros/s/YOUR_DEPLOYMENT_ID/exec"
export GMAIL_TOKEN="your_gmail_token"

# WAHA
export WAHA_URL="http://localhost:3001"
export WAHA_API_KEY="your_waha_api_key"
export WAHA_SESSION="default"

# Your phone
export MY_PHONE="972501234567"
export MY_CHAT_ID="${MY_PHONE}@c.us"
```

### 5. Install Daily Trigger

```bash
cd ~/email-agent
./setup.sh
```

This installs two launchd services:
- `com.aviz.waha` - Starts WAHA Docker on login
- `com.aviz.email-agent` - Runs email processing at 7:00 AM daily

## Usage

### Manual Run

```bash
cd ~/email-agent
claude -p "Process my inbox"
```

### Check Status

```bash
# Launchd services
launchctl list | grep -E "email-agent|waha"

# WAHA connection
curl -s -H "X-Api-Key: $WAHA_API_KEY" "http://localhost:3001/api/sessions"

# View logs
tail -f ~/email-agent/logs/daily.log
```

### Uninstall

```bash
launchctl unload ~/Library/LaunchAgents/com.aviz.email-agent.plist
launchctl unload ~/Library/LaunchAgents/com.aviz.waha.plist
docker stop waha && docker rm waha
```

## Priority Scoring

Emails are scored 0-100 based on:

| Factor | Points | Examples |
|--------|--------|----------|
| **Sender** | +40 max | VIP contacts, clients, team |
| **Subject Keywords** | +30 max | "urgent", "action required", "deadline" |
| **Content Signals** | +20 max | Questions, action requests, deadlines |
| **Recency** | +10 max | Last 2 hours = +10, same day = +5 |

### Priority Levels

| Score | Level | Action |
|-------|-------|--------|
| 75-100 | URGENT | Draft immediately, highlight in summary |
| 50-74 | HIGH | Draft response, include in summary |
| 25-49 | MEDIUM | Include in summary only |
| 0-24 | LOW | Skip or batch |

## Customization

### VIP Contacts

Edit `config/vip-contacts.txt`:

```
boss@company.com | CEO | Always urgent
client@bigco.com | Main Client | High priority
```

### Ignore Patterns

Edit `config/ignore-patterns.txt`:

```
noreply@*
*@linkedin.com
*@github.com
```

### WhatsApp Summary Format

The summary follows this format:

```
INBOX - Jan 14, 2026

Processed: 25 | Urgent: 2 | Drafts: 3

URGENT
- John Smith: Contract Review - needs signature by EOD

HIGH
- Sarah Lee: Q1 Planning - provide budget estimates

DRAFTS CREATED
- Re: Contract Review to john@company.com
- Re: Q1 Planning to sarah@company.com
```

## Project Structure

```
email-agent/
├── CLAUDE.md                 # Agent rules & priority scoring
├── README.md                 # This file
├── setup.sh                  # Install script
├── com.aviz.email-agent.plist # Launchd config
├── config/
│   ├── vip-contacts.txt      # Priority contacts
│   └── ignore-patterns.txt   # Auto-ignore rules
├── logs/
│   └── daily.log             # Execution logs
└── .claude/
    └── skills/
        └── email-processor/  # Processing skill
```

## Dependencies

| Component | Purpose | Location |
|-----------|---------|----------|
| Gmail Skill | Read inbox, create drafts | `~/.claude/skills/gmail/` |
| WhatsApp Skill | Send summaries | `~/.claude/skills/whatsapp/` |
| Email Processor | Analysis & orchestration | `~/.claude/skills/email-processor/` |
| WAHA | WhatsApp HTTP API | Docker container |

## Security

- API keys stored in `config.sh` (gitignored)
- WAHA credentials in Docker environment
- Gmail token in Google Apps Script
- No emails are sent automatically - only drafts created
- No emails are deleted or archived

## Troubleshooting

### WAHA not connecting

```bash
# Check container status
docker ps | grep waha

# View logs
docker logs waha --tail 50

# Restart and re-scan QR
docker restart waha
open http://localhost:3001/dashboard
```

### Gmail API errors

```bash
# Test API directly
source ~/.claude/skills/email-processor/config.sh
curl -sL "$GMAIL_URL?token=$GMAIL_TOKEN&action=inbox&maxResults=1"
```

### Launchd not running

```bash
# Check if loaded
launchctl list | grep email-agent

# Reload
launchctl unload ~/Library/LaunchAgents/com.aviz.email-agent.plist
launchctl load ~/Library/LaunchAgents/com.aviz.email-agent.plist
```

## License

MIT

## Author

**AVIZ** - אברהם יצחק מאיר

---

Built with Claude Code
