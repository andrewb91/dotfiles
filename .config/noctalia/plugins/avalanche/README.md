# Avalanche Noctalia widget

A native Noctalia 5.6+ bar-widget plugin for Colorado Avalanche NHL scores.

## Install

Extract the archive, then add its parent directory as a local plugin source:

```bash
mkdir -p ~/.local/share/noctalia/local-plugins
unzip avalanche-noctalia-plugin.zip -d ~/.local/share/noctalia/local-plugins
noctalia msg plugins source add local-plugins path ~/.local/share/noctalia/local-plugins
noctalia msg plugins list
noctalia msg plugins enable andrew/avalanche
```

Then open Noctalia Settings → Plugins and make sure **Avalanche** is enabled. Add **Avalanche / Score** from the bar's Add-widget picker.

If your build lists the plugin under a slightly different ID, use the exact ID shown by `noctalia msg plugins list`.

## Customize

Edit the constants near the top of `score.luau`:
- `TEAM = "COL"`
- `TEAM_COLOR = "#6F263D"`
- `TEAM_ICON = "󰑃"`

Then reload the plugin from Settings → Plugins, or update the local source.

## Behavior

- Uses Noctalia's native asynchronous HTTP and JSON APIs. No `curl`, `jq`, shell loop, or Polybar markup.
- Schedule refresh: 60 seconds.
- Live game detail refresh: 15 seconds.
- Retains the original two-hour pre-game / six-hour post-game display window.
- Clicking the widget forces a schedule refresh.
