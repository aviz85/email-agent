#!/bin/bash
# Email Agent Setup Script

set -e

echo "Setting up Email Agent..."

# Create logs directory
mkdir -p /Users/aviz/email-agent/logs

# Copy launchd plist
cp /Users/aviz/email-agent/com.aviz.email-agent.plist ~/Library/LaunchAgents/

# Load the service
launchctl load ~/Library/LaunchAgents/com.aviz.email-agent.plist

echo "Done! Email agent scheduled for 7:00 AM daily."
echo ""
echo "Commands:"
echo "  Test now:    cd /Users/aviz/email-agent && claude -p 'Process my inbox'"
echo "  View logs:   tail -f /Users/aviz/email-agent/logs/daily.log"
echo "  Unload:      launchctl unload ~/Library/LaunchAgents/com.aviz.email-agent.plist"
echo "  Status:      launchctl list | grep email-agent"
