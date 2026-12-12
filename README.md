# Dotfiles

Personal dotfiles managed in `~/.config`, including configurations for:

- **rex** — [Rex](rex/README.md) macOS terminal keymap for panes, tabs, and sessions across Mac, server, and pod
- **ghostty** — [Ghostty](https://ghostty.org/) terminal emulator configuration (splits, navigation, terminal reset)
- **nvim** — [LazyVim](https://www.lazyvim.org/) based Neovim configuration with Catppuccin Mocha theme
- **tmux** — [Oh my tmux!](https://github.com/gpakosz/.tmux) with Catppuccin Mocha theme, vim-tmux-navigator, tpm plugins, agent-status notifications
- **fish** — Fish shell configuration
- **yazi** — Terminal file manager with plugins (smart-enter, full-border, git, chmod, diff, ouch, etc.)
- **zsh** — [Prezto](https://github.com/sorin-ionescu/prezto) framework with agnoster theme, git aliases, syntax highlighting, autosuggestions
- **htop** — System monitor configuration
- **uv** — Python package manager configuration

## Quick Start (New Machine)

### 1. Clone into `~/.config`

If `~/.config` already exists and is non-empty:

```bash
cd ~/.config

# Initialize git repo
git init

# Add remote
git remote add origin git@github.com:q9good/dotfiles.git

# Fetch remote content (won't touch working directory)
git fetch origin

# Checkout repo files, overwriting existing ones, leaving others untouched
git checkout origin/main -- .

# Set local branch to track remote, so `git pull` works
git branch -M main
git reset origin/main
git branch --set-upstream-to=origin/main main
```

### 2. Run the installer

```bash
sh ~/.config/install.sh
```

This will:
- **Install common tools** — curl, git, tmux, fzf, fd, ripgrep, bat, eza, zoxide, lazygit, lua, unzip, jq, clipboard tools
- **Install yazi** — via `brew` (macOS), `pacman` (Arch), or `curl` (Ubuntu/Debian)
- **Install yazi plugins** — smart-enter, full-border, toggle-pane, jump-to-char, git, smart-filter, chmod, smart-paste, diff, mime-ext, ouch
- **Install ouch** — multi-format archive tool via cargo
- **Configure tmux** — symlink `~/.tmux.conf`, copy `.tmux.conf.local`
- **Install tpm** — tmux plugin manager
- **Configure zsh** — backup existing dotfiles, install Prezto framework, set up ZDOTDIR symlinks
- **Ghostty terminfo** — prints instructions if `xterm-ghostty` terminfo is missing (for SSH)

### 3. Finalize tmux setup

After running `install.sh`, start tmux and wait ~15 seconds for plugins to auto-install:

```bash
tmux
```

If `prefix + I` doesn't work immediately, run this inside tmux to manually trigger plugin installation:

```bash
# Inside a tmux pane:
cut -c3- ~/.tmux.conf | sh -s _apply_plugins
```

Then `prefix + I` should work, and Catppuccin theme will be active.

## Features

### Neovim LSP Support

Enabled via LazyVim extras (`lazyvim.json`):

| Language | Extra | LSP Server |
|----------|-------|------------|
| C/C++ | `lang.clangd` | clangd |
| Rust | `lang.rust` | rust-analyzer |
| Python | `lang.python` | basedpyright / pyright |
| Markdown | `lang.markdown` | marksman |

> **clangd tip**: clangd looks for `compile_commands.json` in the project root and `build/` by default. For custom paths, create a `.clangd` file in the project root:
> ```yaml
> CompileFlags:
>   CompilationDatabase: /path/to/build/directory
> ```

### Seamless Navigation

`C-h/j/k/l` works seamlessly across tmux panes, Neovim splits, and classic vim splits thanks to [vim-tmux-navigator](https://github.com/christoomey/vim-tmux-navigator), configured on all three sides (tmux `is_vim` forwarding, Neovim plugin, and classic-vim plugin).

Classic vim's side lives in `vim/.vimrc` (symlinked to `~/.vimrc` by `install.sh`, which also installs the plugin as a vim8 native package under `~/.vim/pack/plugins/start/`). It sources Vim's distributed defaults so nothing regresses; put personal/per-machine vim tweaks in `~/.vimrc.local` (sourced last, not tracked). If a machine already had a `~/.vimrc`, `install.sh` migrates it into `~/.vimrc.local` so existing settings keep loading.

### Zsh (Prezto Framework)

Zsh configuration lives in `zsh/` (deployed to `~/.config/zsh/` via `ZDOTDIR`), managed by [Prezto](https://github.com/sorin-ionescu/prezto).

#### Modules

| Module | Purpose |
|--------|---------|
| `environment` | Shell options, smart URLs, job control |
| `terminal` | Auto-set tab/window titles |
| `editor` | Emacs key bindings, dot-expansion (`....` → `../..`), `sudo` insertion (`Ctrl+X Ctrl+S`) |
| `history` | Extended history, dedup, share across sessions (50k entries) |
| `directory` | `AUTO_CD`, `AUTO_PUSHD`, directory stack aliases (`d`, `1`–`9`) |
| `utility` | Safe ops (`cp`/`mv`/`rm` prompt before overwrite) |
| `git` | Git aliases (`gco`, `gp`, `gl`, `gs`, `gd`, etc.) |
| `completion` | Tab completion with fuzzy matching, caching, menu selection |
| `syntax-highlighting` | Real-time command syntax coloring |
| `history-substring-search` | `↑`/`↓` searches history by typed substring |
| `autosuggestions` | Fish-style gray text suggestions from history |
| `prompt` | Sorin theme (git status, exit code on failure) |

#### Key Bindings

| Key | Action | Source |
|-----|--------|--------|
| `Ctrl+R` | Fuzzy history search | fzf |
| `Ctrl+T` | Fuzzy file search & insert path | fzf |
| `Alt+C` | Fuzzy cd into directory | fzf |
| `↑` / `↓` | History substring search (type prefix first) | history-substring-search |
| `Ctrl+F` / `→` | Accept autosuggestion | autosuggestions |
| `Ctrl+X Ctrl+E` | Edit command in `$EDITOR` | editor |
| `Ctrl+X Ctrl+S` | Prepend `sudo` to current command | editor |
| `z <query>` | Smart directory jump | zoxide |
| `d` | Show directory stack | directory |
| `1`–`9` | Jump to nth previous directory | directory |

#### Customization

- **Theme**: Edit `zsh/.zpreztorc` → `zstyle ':prezto:module:prompt' theme 'sorin'`. Available: `pure`, `agnoster`, `powerlevel10k`, `steeef`, etc.
- **Modules**: Add/remove entries in the `pmodule` list in `zsh/.zpreztorc`
- **Aliases**: Add personal aliases at the bottom of `zsh/.zshrc`
- **Update Prezto**: `cd ~/.local/share/zprezto && git pull && git submodule update --init --recursive`

### Recommended Workflow (SSH)

```
Ghostty ──SSH──▶ Remote tmux ──▶ nvim + panes
```

- **Do not nest tmux locally**. Run tmux only on the remote machine so that `C-h/j/k/l` navigation and OSC 52 clipboard work correctly.
- SSH disconnect → remote tmux session survives. Reconnect with `ssh host` + `tmux attach`.
- Clipboard is handled by **OSC 52** (terminal-level), no X11 forwarding needed.

## Cheatsheet

### Ghostty (Terminal Emulator, Catppuccin Mocha theme)

Features: `copy-on-select`, `background-opacity = 0.88`, `background-blur-radius = 12`, `macos-titlebar-style = transparent`.

#### Tabs & Windows (macOS defaults)

| Key | Action |
|-----|--------|
| `Cmd+T` | New tab |
| `Cmd+W` | Close tab / split |
| `Cmd+N` | New window |
| `Cmd+1-9` | Switch to tab by number |
| `Cmd+Shift+[` / `]` | Previous / next tab |

#### Splits

| Key | Action | Source |
|-----|--------|--------|
| `Alt+\` | Split right (vertical) | custom |
| `Alt+-` | Split down (horizontal) | custom |
| `Alt+x` | Close current split | custom |
| `Cmd+D` | Split right | macOS default |
| `Cmd+Shift+D` | Split down | macOS default |
| `C-h/j/k/l` | Navigate splits (performable — passes through to tmux/nvim when at edge) | custom |

#### Misc

| Key | Action | Source |
|-----|--------|--------|
| `Cmd+K` | Clear screen + scrollback | macOS default |
| `Ctrl+Shift+R` | Reset terminal (fix garbled output after SSH disconnect) | custom |
| `Cmd+Shift+,` | Reload config | macOS default |

### Rex (macOS terminal and session multiplexer)

The only Rex prefix is `` ` `` (backtick). `Alt` is the macOS Option key.

| Key | Action |
|-----|--------|
| `Ctrl + arrow keys` / `Ctrl+H/J/K/L` | Focus a neighboring pane, including panes running agents |
| `prefix + arrow keys` / `Alt + arrow keys` | Resize a pane in steps of 1 / 5 |
| `prefix + Shift + arrow keys` | Move a pane in that direction |
| `prefix + -` / `_` | Split down / right |
| `prefix + z` / `Space` | Toggle pane zoom / balance the split layout |
| `Cmd+1-9` / `Alt+Cmd+1-9` | Jump to a session across hosts / a tab in the current session |

See the [Rex guide](rex/README.md), [complete key reference](rex/KEYBINDINGS.md),
and [agent orchestration guide](rex/ORCHESTRATION.md).

### Tmux (Oh my tmux!, prefix = `` ` ``)

#### Session & Window

| Key | Action |
|-----|--------|
| `prefix + c` | New window |
| `prefix + ,` | Rename window |
| `prefix + &` | Kill window |
| `prefix + C-h` / `C-l` | Previous / next window (repeatable) |
| `prefix + 0-9` | Switch to window by number |
| `prefix + d` | Detach session |
| `prefix + $` | Rename session |
| `prefix + s` | List sessions |

#### Agent Status & Notifications

Tracks Claude Code agents and long-running shell commands (≥ 8 s) across all tmux sessions. Status is shown in the right side of the status bar.

| Status bar | Meaning |
|-----------|---------|
| `⚡N` | N sessions with Claude actively working |
| `✓N` | N sessions where Claude just finished |
| `⏸N` | N sessions waiting for user input |
| `⏱[win]` | Long shell command recently completed in window `win` |

When an event triggers, a small popup appears in the **top-right corner**:

| Popup icon | Event | Auto-close |
|-----------|-------|-----------|
| `▲ ▲` DONE | Claude task finished | 5 s |
| `▓ ▓` APPROVE? | Claude waiting for tool permission | 10 s |
| `⏱ ⏱` `bash 42s` | Shell command finished (≥ 8 s) | 5 s |

Press **Enter** inside a popup to jump to the triggering window. Press **q** to dismiss early.
After jumping, press `prefix + Enter` to jump back (stack-based, supports nested jumps).
The popup is silently skipped when you are already viewing the triggering window.

| Key | Action |
|-----|--------|
| `prefix + S` | **Agent session switcher** — fzf popup listing all sessions with ⚡/✓/⏸ status |
| `prefix + N` | **Jump to next Done session** — switches to the first session where Claude just finished |
| `prefix + A` | Toggle pane synchronization on/off |
| `prefix + C-n` | Toggle monitor-silence notify |

#### Pane — Create / Navigate / Close

| Key | Action |
|-----|--------|
| `prefix + -` | Split horizontally (below) |
| `prefix + \` | Split vertically (right) |
| `C-h/j/k/l` | Navigate panes & nvim windows seamlessly (vim-tmux-navigator) |
| `prefix + q` | Show pane numbers (then press number to jump) |
| `prefix + x` | Kill pane |

#### Pane — Move / Swap / Layout

| Key | Action |
|-----|--------|
| `prefix + <` / `>` | Swap current pane with previous / next (Oh my tmux!) |
| `prefix + {` / `}` | Swap current pane with previous / next (tmux native) |
| `prefix + C-o` | Rotate all panes clockwise |
| `prefix + M-o` | Rotate all panes counter-clockwise |
| `prefix + Space` | Cycle through built-in layouts (even-h/v, main-h/v, tiled) |
| `prefix + !` | Break current pane into a new window |
| `prefix + M` | Move current pane to another window (prompts for target index) |

#### Pane — Resize / Zoom / Misc

| Key | Action |
|-----|--------|
| `prefix + H/J/K/L` | Resize pane left/down/up/right (repeatable) |
| `prefix + z` | Toggle pane zoom (temporary fullscreen, panes still exist) |
| `prefix + +` | Maximize pane (break to new window, press again to restore — Oh my tmux!) |
| `prefix + k` | Clear screen + scrollback (Ctrl+L is taken by vim-tmux-navigator) |
| `prefix + m` | Toggle mouse on/off |

#### Plugins & Config

| Key | Action |
|-----|--------|
| `prefix + I` | Install tpm plugins |
| `prefix + u` | Update tpm plugins |
| `prefix + r` | Reload tmux configuration |
| `prefix + e` | Edit `.tmux.conf.local` |
| `prefix + t` | Show clock |

#### Copy Mode (vi style, `mode-keys vi`)

| Key | Action |
|-----|--------|
| `prefix + [` | Enter copy mode |
| `h/j/k/l` | Move cursor (left/down/up/right) |
| `v` | Begin selection |
| `y` | Copy selection to OS clipboard & exit |
| `prefix + p` | Paste buffer (also `prefix + ]`) |
| Mouse drag | Select & auto-copy to clipboard |
| Double-click / Triple-click | Select word / line & copy |

---

### Neovim (LazyVim)

> Full keybinding reference: [`nvim-key.md`](nvim-key.md)
>
> **Note**: Neovim 0.11.2+ removed `:LspRestart`. Use `:lsp restart [server]` instead.

#### General

| Key | Action |
|-----|--------|
| `<Space>` | Leader key |
| `<leader>qq` | Quit all |
| `<leader>e` | Open/close file explorer (Snacks Explorer) |
| `<leader>y` | Open yazi in current file's directory |
| `<leader>Y` | Open yazi in cwd |
| `<leader>ff` | Find files |
| `<leader>/` | Live grep |
| `<leader>fb` | Find buffers |
| `<leader>fr` | Recent files |
| `<leader>fn` | New file |
| `<leader>?` | Show keybindings (which-key) |

#### File Explorer (Snacks Explorer)

| Key | Action |
|-----|--------|
| `l` / `h` | Enter directory / collapse directory |
| `a` / `d` / `r` | Add / delete / rename file |
| `y` / `c` / `m` / `p` | Yank path / copy / move / paste |
| `H` / `I` | Toggle hidden files / gitignored files |
| `Z` | Collapse all directories |
| `.` / `<BS>` | Focus directory / go up |

#### Window & Buffer

| Key | Action |
|-----|--------|
| `C-h/j/k/l` | Navigate between nvim splits & tmux panes (vim-tmux-navigator) |
| `<leader>-` / `<leader>\` | Split below / right |
| `<leader>wx` | Close window (consistent with tmux `prefix+x`) |
| `<leader>wd` | Close window (LazyVim default) |
| `<leader>bd` / `<leader>bo` | Delete buffer / delete other buffers |
| `<S-h>` / `<S-l>` | Previous / next buffer |

#### LSP & Code

| Key | Action |
|-----|--------|
| `gd` | Go to definition |
| `gD` | Go to declaration |
| `gr` | Go to references |
| `gI` | Go to implementation |
| `gy` | Go to type definition |
| `K` | Hover documentation |
| `<leader>ca` | Code action |
| `<leader>cr` | Rename symbol |
| `<leader>cf` | Format code |
| `<leader>cd` | Line diagnostics |
| `[d` / `]d` | Previous / next diagnostic |
| `:lsp restart clangd` | Restart clangd (Neovim 0.11.2+) |

#### Flash (Quick Jump)

| Key | Action |
|-----|--------|
| `s` | Flash jump (type chars to jump) |
| `S` | Flash Treesitter select |

#### Git

| Key | Action |
|-----|--------|
| `<leader>gg` | LazyGit |
| `<leader>gb` | Git blame line |
| `<leader>ghp` | Preview hunk |
| `<leader>ghs` / `<leader>ghr` | Stage / reset hunk |
| `[h` / `]h` | Previous / next hunk |

#### Diagnostics & Trouble

| Key | Action |
|-----|--------|
| `<leader>xx` | Diagnostics list (Trouble) |
| `<leader>xX` | Buffer diagnostics (Trouble) |
| `<leader>xt` | TODO list (Trouble) |
| `<leader>sr` | Search & replace (grug-far, multi-file) |

---

### Yazi (Terminal File Manager)

#### Navigation

| Key | Action |
|-----|--------|
| `h` / `l` | Parent directory / enter directory or open file (smart-enter) |
| `j` / `k` | Move down / up |
| `J` / `K` | Navigate parent directory entries (parent-arrow) |
| `g g` | Go to top |
| `G` | Go to bottom |
| `g r` | cd to Git repository root |
| `f` | Jump to character (jump-to-char) |
| `F` | Smart filter |

#### File Operations

| Key | Action |
|-----|--------|
| `Space` | Toggle file selection |
| `v` | Enter visual (bulk select) mode |
| `y` | Copy (yank) selected |
| `x` | Cut selected |
| `p` | Paste |
| `P` | Paste into hovered directory (smart-paste) |
| `d` | Trash selected |
| `D` | Permanently delete selected |
| `r` | Rename |
| `a` | Create file |
| `c m` | Chmod on selected files |
| `d d` | Diff selected with hovered file |
| `C` | Compress selected files with ouch |
| `l` (on archive) | Extract archive with ouch (via smart-enter → opener) |
| `.` | Toggle hidden files |

#### Tabs & UI

| Key | Action |
|-----|--------|
| `t t` | New tab in hovered directory (smart-tab) |
| `1-9` | Switch to tab by number |
| `T` | Maximize / restore preview pane |
| `t h` | Hide / show preview pane |
| `q` | Quit (confirms if multiple tabs open) |
| `!` | Open shell in current directory (`exit` or `Ctrl+D` to return) |

---

## Tmux Theme

The current theme is **Catppuccin Mocha**, loaded via tpm plugin. To change:

1. `prefix + e` to edit `.tmux.conf.local`
2. Modify the `@catppuccin_flavor` option or swap the theme plugin
3. Save and `prefix + r` to reload

## Supported Platforms

| Platform | Package Manager | Notes |
|----------|----------------|-------|
| **macOS** | `brew` | Common tools auto-installed |
| **Arch Linux** | `pacman` | Common tools auto-installed |
| **Ubuntu/Debian** | `curl` | yazi as musl binary; other tools need manual install |
