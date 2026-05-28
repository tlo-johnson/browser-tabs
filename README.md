# hammerspoon-browser-tabs

Keyboard-driven browser tab switcher for macOS, powered by Hammerspoon.

## How it works

- A WebSocket relay (`relay/`) runs as a persistent background service
- Browser extensions (`chrome/`, `firefox/`) connect to the relay and stream tab events
- Hammerspoon connects to the relay and maintains a local tab store
- A hotkey opens a fuzzy chooser over all open tabs across all connected browsers and profiles

## Structure

```
chrome/   Chrome extension (MV3)
firefox/  Firefox extension (MV2)
relay/    Node.js WebSocket relay server
```

## Setup

### 1. Relay

Requires Node.js.

```sh
cd relay
npm install
```

Start manually:
```sh
node relay.js
```

For automatic startup on login, install as a launchd service (see below).

### 2. Browser extensions

**Chrome:** `chrome://extensions` → Enable Developer mode → Load unpacked → select `chrome/`

**Firefox:** `about:debugging#/runtime/this-firefox` → Load Temporary Add-on → select `firefox/manifest.json`

### 3. Hammerspoon

The Hammerspoon config (`browser-tab-store.lua`) connects to the relay automatically on startup. Tab switching is exposed via `switcher.lua`, which combines browser tabs and projects into a single fuzzy chooser — bound to F18 by default.

## launchd (auto-start relay on login)

Run the setup script — it installs npm dependencies, generates the launchd plist with correct paths for the current machine, and loads the service:

```sh
./setup.sh
```

To unload:
```sh
launchctl unload ~/Library/LaunchAgents/com.local.hammerspoon-browser-tabs.plist
```

## Troubleshooting

**Check the relay is running:**
```sh
launchctl list | grep hammerspoon-browser-tabs
# PID in first column means it's running; "-" means it's not
```

**View relay logs:**
```sh
tail -f /tmp/hammerspoon-browser-tabs.log
```

**Restart the relay:**
```sh
launchctl unload ~/Library/LaunchAgents/com.local.hammerspoon-browser-tabs.plist
launchctl load ~/Library/LaunchAgents/com.local.hammerspoon-browser-tabs.plist
```

**Hammerspoon shows "Could not connect to relay":** The relay isn't running. Check the logs above and ensure the service is loaded.

**No tabs in the chooser:** Open the browser extension's background page console and check for WebSocket errors. In Chrome: `chrome://extensions` → the extension → "Service Worker". In Firefox: `about:debugging` → the extension → "Inspect".

**Firefox extension stops working after browser restart:** Firefox removes temporary add-ons on restart. Reload it via `about:debugging`.

**Chrome service worker disconnects periodically:** The extension uses an alarm-based keepalive — it should reconnect within 25 seconds automatically.
