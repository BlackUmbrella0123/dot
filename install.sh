#!/bin/sh

set -eu

ESC=$(printf '\033')
COLOR_INFO="${ESC}[1;34m"
COLOR_SUCCESS="${ESC}[1;32m"
COLOR_WARN="${ESC}[1;33m"
COLOR_ERROR="${ESC}[1;31m"
COLOR_RESET="${ESC}[0m"

# Name of the app currently being processed; prefixed to every log line as [App]
APP=""
log_info() { printf "%s[INFO]%s %s%s\n" "$COLOR_INFO" "$COLOR_RESET" "${APP:+[$APP] }" "$1"; }
log_success() { printf "%s[SUCCESS]%s %s%s\n" "$COLOR_SUCCESS" "$COLOR_RESET" "${APP:+[$APP] }" "$1"; }
log_warn() { printf "%s[WARN]%s %s%s\n" "$COLOR_WARN" "$COLOR_RESET" "${APP:+[$APP] }" "$1"; }
log_error() { printf "%s[ERROR]%s %s%s\n" "$COLOR_ERROR" "$COLOR_RESET" "${APP:+[$APP] }" "$1" >&2; }

detect_os() {
  KERNEL=$(uname -s)
  case "$KERNEL" in
  Linux)
    if [ -f /proc/sys/kernel/osrelease ] && grep -qi "microsoft" /proc/sys/kernel/osrelease 2>/dev/null; then
      OS_TYPE="WSL"
    elif [ -f /proc/version ] && grep -qi "microsoft" /proc/version 2>/dev/null; then
      OS_TYPE="WSL"
    else
      OS_TYPE="Linux"
    fi
    ;;
  Darwin)
    OS_TYPE="macOS"
    ;;
  *BSD* | DragonFly)
    OS_TYPE="BSD"
    ;;
  *)
    OS_TYPE="unknown"
    ;;
  esac
  echo "$OS_TYPE"
}

# Is a command on PATH?
has_cmd() {
  command -v "$1" >/dev/null 2>&1
}

# Is a macOS .app bundle installed? (GUI apps often aren't on PATH)
has_app() {
  [ "$OS" = "macOS" ] || return 1
  [ -d "/Applications/$1.app" ] || [ -d "$HOME/Applications/$1.app" ]
}

log_skip() { log_info "Skipping (not installed)"; }

make_link() {
  _src="$1"
  _dst="$2"

  # Already pointing at the right place: nothing to do
  if [ -L "$_dst" ] && [ "$(readlink "$_dst")" = "$_src" ]; then
    log_info "Linked: $_dst"
    return 0
  fi

  _dst_dir=$(dirname "$_dst")
  if [ ! -d "$_dst_dir" ]; then
    log_info "Creating parent directory: $_dst_dir"
    mkdir -p "$_dst_dir"
  fi

  if [ -L "$_dst" ]; then
    log_warn "$_dst links elsewhere ($(readlink "$_dst")). Replacing..."
    rm "$_dst"
  elif [ -e "$_dst" ]; then
    _timestamp=$(date +%Y%m%d_%H%M%S)
    _backup="$_dst.backup.$_timestamp"
    log_warn "$_dst exists as a real file/folder. Backing up to $_backup..."
    mv "$_dst" "$_backup"
  fi

  log_success "Linking $_dst -> $_src"
  ln -s "$_src" "$_dst"
}

main() {
  OS=$(detect_os)
  DOT_DIR=$(cd "$(dirname "$0")" && pwd)

  # Emacs
  APP="Emacs"
  if has_cmd emacs; then
    make_link "$DOT_DIR/emacs/early-init.el" "$HOME/.config/emacs/early-init.el"
    make_link "$DOT_DIR/emacs/init.el" "$HOME/.config/emacs/init.el"
  else
    log_skip
  fi

  # Ghostty
  APP="Ghostty"
  if has_cmd ghostty || has_app "Ghostty"; then
    if [ "$OS" = "macOS" ]; then
      make_link "$DOT_DIR/ghostty/config.ghostty" "$HOME/Library/Application Support/com.mitchellh.ghostty/config.ghostty"
    else
      make_link "$DOT_DIR/ghostty/config.ghostty" "$HOME/.config/ghostty/config.ghostty"
    fi
  else
    log_skip
  fi

  # Helix
  APP="Helix"
  if has_cmd helix || has_cmd hx; then
    make_link "$DOT_DIR/helix/config.toml" "$HOME/.config/helix/config.toml"
  else
    log_skip
  fi

  # Herdr
  APP="Herdr"
  if has_cmd herdr; then
    make_link "$DOT_DIR/herdr/config.toml" "$HOME/.config/herdr/config.toml"
  else
    log_skip
  fi

  # Herdr-App
  APP="Herdr-App"
  if has_cmd herdr-app; then
    make_link "$DOT_DIR/herdr-app/settings.json" "$HOME/.config/herdr-app/settings.json"
    make_link "$DOT_DIR/herdr-app/keys.json" "$HOME/.config/herdr-app/keys.json"
    make_link "$DOT_DIR/herdr-app/themes/my-catppuccin-mocha.json" "$HOME/.config/herdr-app/themes/my-catppuccin-mocha.json"
  else
    log_skip
  fi

  # JetBrains IDE
  APP="JetBrains IDE"
  if has_cmd pycharm || has_cmd idea || has_cmd datagrip; then
    make_link "$DOT_DIR/vim/ideavimrc" "$HOME/.ideavimrc"
  else
    log_skip
  fi

  # Neovim
  APP="Neovim"
  if has_cmd nvim; then
    make_link "$DOT_DIR/nvim/init.lua" "$HOME/.config/nvim/init.lua"
  else
    log_skip
  fi

  # Rex
  APP="Rex"
  if has_cmd rex; then
    make_link "$DOT_DIR/rex/init.lua" "$HOME/.config/rex/init.lua"
  else
    log_skip
  fi

  # Tmux
  APP="Tmux"
  if has_cmd tmux; then
    make_link "$DOT_DIR/tmux/tmux.conf" "$HOME/.config/tmux/tmux.conf"
  else
    log_skip
  fi

  # Vim
  APP="Vim"
  if has_cmd vim; then
    make_link "$DOT_DIR/vim/init.vim" "$HOME/.vim/vimrc"
  else
    log_skip
  fi

  # VSCode
  APP="VSCode"
  if has_cmd code || has_app "Visual Studio Code"; then
    if [ "$OS" = "macOS" ]; then
      make_link "$DOT_DIR/vscode/keybindings.json" "$HOME/Library/Application Support/Code/User/keybindings.json"
      make_link "$DOT_DIR/vscode/settings.json" "$HOME/Library/Application Support/Code/User/settings.json"
    else
      make_link "$DOT_DIR/vscode/keybindings.json" "$HOME/.config/Code/User/keybindings.json"
      make_link "$DOT_DIR/vscode/settings.json" "$HOME/.config/Code/User/settings.json"
    fi
  else
    log_skip
  fi

  # WezTerm
  APP="WezTerm"
  if has_cmd wezterm || has_app "WezTerm"; then
    make_link "$DOT_DIR/wezterm/wezterm.lua" "$HOME/.config/wezterm/wezterm.lua"
  else
    log_skip
  fi

  # Zed
  APP="Zed"
  if has_cmd zed; then
    make_link "$DOT_DIR/zed/keymap.json" "$HOME/.config/zed/keymap.json"
    make_link "$DOT_DIR/zed/settings.json" "$HOME/.config/zed/settings.json"
  else
    log_skip
  fi

  APP=""
}

main "$@"
