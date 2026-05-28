#!/bin/bash
set -e

REPO="$(cd "$(dirname "$0")" && pwd)"
NODE="$(which node 2>/dev/null || echo '')"

LABEL="com.local.hammerspoon-browser-tabs"
PLIST="$HOME/Library/LaunchAgents/$LABEL.plist"

if [ -z "$NODE" ]; then
  echo "error: node not found in PATH"
  exit 1
fi

echo "repo: $REPO"
echo "node: $NODE"

cd "$REPO/relay" && npm ci --silent

cat > "$PLIST" << EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key>
  <string>$LABEL</string>
  <key>ProgramArguments</key>
  <array>
    <string>$NODE</string>
    <string>$REPO/relay/relay.js</string>
  </array>
  <key>WorkingDirectory</key>
  <string>$REPO/relay</string>
  <key>RunAtLoad</key>
  <true/>
  <key>KeepAlive</key>
  <true/>
  <key>StandardOutPath</key>
  <string>/tmp/hammerspoon-browser-tabs.log</string>
  <key>StandardErrorPath</key>
  <string>/tmp/hammerspoon-browser-tabs.log</string>
</dict>
</plist>
EOF

launchctl unload "$PLIST" 2>/dev/null || true
launchctl load "$PLIST"

echo "relay service installed and started"
