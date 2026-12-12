# Rex config

Rex loads `~/.config/rex/init.lua` on the Mac. The keymap uses a single
backtick prefix and keeps the session shortcuts for Mac → server → pod.
Press backtick twice to type a literal backtick.

## Key bindings

| Key | Action |
|-----|--------|
| `Ctrl + arrow keys` / `Ctrl+H/J/K/L` | Focus a neighboring pane, including panes running agents |
| `prefix + arrow keys` | Resize a pane in steps of 1 |
| `Alt + arrow keys` | Resize a pane in steps of 5; no prefix |
| `prefix + Shift + arrow keys` | Move the pane in the layout |
| `prefix + h/j/k/l` | Focus a pane in that direction |
| `prefix + -` / `_` | Split down / right |
| `prefix + z` / `+` | Toggle pane zoom |
| `prefix + Space` | Balance the current split layout |
| `prefix + !` / `@` | Move a pane into a new / existing tab |
| `prefix + c` / `Ctrl+h/l` | New tab / previous or next tab |
| `Cmd+1-9` | Select a session across Mac, server, and pod |
| `Alt+Cmd+1-9` | Select a tab in the current session |

See [KEYBINDINGS.md](KEYBINDINGS.md) for the full map, including floating panes,
copy mode, close confirmations, and session management. `Alt` is Option on
macOS.

## Agent orchestration

See [Rex 编排：架构与关键实现路径](ORCHESTRATION.md) for the shared pod
session, SSH workspaces, and the controller and worker entry points.

## Reload

Press the prefix followed by `r`, or run:

```sh
rex config check ~/.config/rex/init.lua
rex config reload
```

The session shortcuts use the current slot map in
`~/.cache/rex-session-shortcuts/sessions.json`.
