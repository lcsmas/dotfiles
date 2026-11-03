#!/bin/sh
# Machine state for the dedicated Slack instance (idempotent): native host manifest for the link-router extension,
# and slack-url-open as x-scheme-handler/slack. The sway autostart line (01-app-asahi.conf, gitignored) runs
# ~/dotfiles/bin/slack-instance --app=https://app.slack.com/client.
set -eu
here=$(cd "$(dirname "$0")" && pwd)
id=$(cat "$here/ext-id")
mkdir -p "$HOME/.config/chromium-slack/NativeMessagingHosts" "$HOME/.local/share/applications" "$HOME/.local/state"
cat > "$HOME/.config/chromium-slack/NativeMessagingHosts/com.lmas.slack_link_router.json" <<J
{
  "name": "com.lmas.slack_link_router",
  "description": "Open links clicked in the Slack instance in the main Chromium",
  "path": "$here/host",
  "type": "stdio",
  "allowed_origins": ["chrome-extension://$id/"]
}
J
cat > "$HOME/.local/share/applications/slack-url-open.desktop" <<J
[Desktop Entry]
Name=Slack (dedicated instance) link handler
Exec=$HOME/dotfiles/bin/slack-url-open %u
Type=Application
NoDisplay=true
MimeType=x-scheme-handler/slack;
J
env -u CHROME_DESKTOP xdg-mime default slack-url-open.desktop x-scheme-handler/slack
update-desktop-database "$HOME/.local/share/applications" 2>/dev/null || true
echo "installed: host $here/host (ext $id), slack:// -> $(xdg-mime query default x-scheme-handler/slack)"
