# claude-usage-quickshell

A tiny [Quickshell](https://quickshell.org) widget that shows how much of your
**Claude plan** you have used: the 5-hour session window and the weekly window.

![widget](screenshot.png)

```
󰚩 10·53%      session · weekly
```

- **Hover**: shows when each window resets: `5h 16:10 · 7d Thu 04:00`
- **Left click**: opens `claude.ai/settings/usage`
- **Right click**: refreshes now
- Colour turns amber at 70% and red at 90% (worse of the two), grey when the data is stale

## Requirements

- [Claude Code](https://claude.com/claude-code) logged in with a Claude subscription
  (Pro / Max). The widget reads the token Claude Code stores in
  `~/.claude/.credentials.json`.
- Quickshell, `python3`, a Nerd Font for the icon (optional).

## Install

```sh
git clone https://github.com/Casciel/claude-usage-quickshell ~/.config/quickshell/ClaudeUsage
```

Then use it anywhere in your config:

```qml
import "ClaudeUsage"

// in your bar / notch:
ClaudeUsageWidget {
    color: "white"          // optional: warnColor, critColor, staleColor,
    fontSize: 12            // fontFamily, iconFont, iconSize, icon, spacing
}
```

Only want the numbers? Use the `ClaudeUsage` singleton directly:
`ClaudeUsage.sessionPct`, `ClaudeUsage.weeklyPct`, `ClaudeUsage.sessionResets`,
`ClaudeUsage.weeklyResets`, `ClaudeUsage.level` (`ok`/`warn`/`crit`),
`ClaudeUsage.stale`, `ClaudeUsage.refresh()`. Polling interval:
`ClaudeUsage.interval` (default 5 min).

You can also run the script alone:

```sh
./claude-usage.py
# {"plan": "pro", "session": {"pct": 10, "resets": "..."}, "weekly": {"pct": 53, "resets": "..."}, "stale": false}
```

## How it works / privacy

`claude-usage.py` sends the Claude Code OAuth token **only** to
`api.anthropic.com/api/oauth/usage` (the same endpoint Claude Code's `/usage`
uses) and caches the last good answer in `~/.cache/claude-usage-quickshell/`.
It never refreshes or writes the token. If the token expires (you haven't
used Claude Code in a while), the widget keeps showing the last value in grey
until Claude Code refreshes it.

This endpoint is not a documented public API and may change.

---

## Português

Widget para Quickshell que mostra quanto do seu plano Claude já foi usado:
a sessão de 5 horas e o limite semanal. Passe o mouse para ver quando cada
limite reinicia; clique para abrir a página de uso; clique direito para atualizar.
Precisa do Claude Code logado. Instalação: clone em `~/.config/quickshell/ClaudeUsage`
e use `ClaudeUsageWidget {}` com `import "ClaudeUsage"`.

## License

MIT
