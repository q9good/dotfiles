#
# Environment variables for ALL zsh invocations (including scripts).
# Managed by dotfiles repo — do not edit directly; edit zsh/.zshenv in ~/.config.
#

# Cargo / Rust
[ -f "$HOME/.cargo/env" ] && . "$HOME/.cargo/env"

# Homebrew
if [ -x /opt/homebrew/bin/brew ]; then
    eval "$(/opt/homebrew/bin/brew shellenv)"
elif [ -x /usr/local/bin/brew ]; then
    eval "$(/usr/local/bin/brew shellenv)"
fi

# Homebrew 镜像统一在 ~/.config/zsh/.zshrc 中配置（北外 BFSU）
