# ai-notify-bridge

Desktop notification bridge for [DDEV AI](https://github.com/trebormc/ddev-ai-workspace) containers. Receives HTTP notifications from Docker containers (OpenCode, Claude Code, Ralph) and shows desktop notifications with sound on the host machine.

This is a **host-level tool** — install it once and all your DDEV projects share the same notification bridge.

## Quick Install

```bash
curl -fsSL https://raw.githubusercontent.com/trebormc/ai-notify-bridge/main/install.sh | bash
```

This installs the bridge and sets up a systemd user service that starts automatically on login.

## Requirements (Linux only)

```bash
sudo apt install libnotify-bin pulseaudio-utils python3
```

## How it works

```
Container (OpenCode / Claude Code / Ralph)
  |  curl -s --connect-timeout 1 -X POST http://host.docker.internal:5454/notify
  |       -H 'Content-Type: application/json'
  |       -d '{"title":"Task completed","message":"All done"}'
  v
Host (port 5454)
  |- notify-send -> Desktop notification
  |- paplay      -> System sound
```

All DDEV AI containers reach the host via `host.docker.internal:5454`. If the bridge is not running, the `curl` call fails silently (connection refused is instant on localhost) -- no timeouts or errors in the container.

## Usage

```bash
ai-notify start    # Start the bridge
ai-notify stop     # Stop the bridge
ai-notify status   # Check if running
ai-notify test     # Send a test notification
```

Or via systemd:

```bash
systemctl --user start ai-notify
systemctl --user stop ai-notify
systemctl --user status ai-notify
```

## Configuration

Environment variables (set in your shell profile):

| Variable | Default | Description |
|----------|---------|-------------|
| `AI_NOTIFY_PORT` | `5454` | Port to listen on |
| `AI_NOTIFY_SOUND` | `/usr/share/sounds/freedesktop/stereo/dialog-information.oga` | Sound file to play |

## Container Integration

**OpenCode:** Notifications are pre-configured via the `opencode-notifier.json` plugin (ships with [drupal-ai-agents](https://github.com/trebormc/drupal-ai-agents)). No setup needed.

**Claude Code:** Add a hook to `~/.ddev/claude-code/settings.json`:

```json
{
  "hooks": {
    "Stop": [
      {
        "matcher": "",
        "hooks": [
          {
            "type": "command",
            "command": "curl -s --connect-timeout 1 -X POST http://host.docker.internal:5454/notify -H 'Content-Type: application/json' -d '{\"title\":\"Claude Code\",\"message\":\"Session finished\"}'"
          }
        ]
      }
    ]
  }
}
```

## Files Installed

| File | Purpose |
|------|---------|
| `~/.local/bin/ai-notify-bridge.py` | Python HTTP server |
| `~/.local/bin/ai-notify` | CLI management script |
| `~/.config/systemd/user/ai-notify.service` | Auto-start on login |
| `~/.local/state/ai-notify-bridge.pid` | PID tracking (created at runtime) |

## Uninstall

```bash
curl -fsSL https://raw.githubusercontent.com/trebormc/ai-notify-bridge/main/uninstall.sh | bash
```

## Part of DDEV AI Workspace

This tool is part of [DDEV AI Workspace](https://github.com/trebormc/ddev-ai-workspace). It works with any DDEV project that has OpenCode, Claude Code, or Ralph installed.

## Disclaimer

This project is not affiliated with Anthropic, OpenCode, DDEV, or Beads. See [menetray.com](https://menetray.com) for more information.

## License

Apache-2.0. See [LICENSE](LICENSE).
