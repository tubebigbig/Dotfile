#!/usr/bin/env bash
# =====================================================
#  Dotfile 一鍵安裝（macOS）：Ghostty + tmux + LazyVim + Oh My Zsh + Claude Code
#
#  用法：
#    ./install.sh            完整安裝（可以重複執行：已經裝好的會跳過，拿來「更新」也行）
#    ./install.sh --links    只建立設定檔連結，不安裝任何軟體
#    ./install.sh --dry-run  只列出會做什麼，不實際改任何東西
#
#  原本的設定檔不會被覆蓋，而是移到 ~/.dotfiles-backup/<時間>/
#  注意：macOS 內建的是 bash 3.2，這個檔案刻意不用 bash 4 以後的語法
# =====================================================
set -eEuo pipefail

DOTFILES="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd -P)"
BACKUP_DIR="$HOME/.dotfiles-backup/$(date +%Y%m%d-%H%M%S)"
GHOSTTY_DIR="$HOME/Library/Application Support/com.mitchellh.ghostty"
DRY_RUN=0
LINKS_ONLY=0
WARNINGS=""

# ---------- 輸出 ----------
if [[ -t 1 ]]; then
  BOLD=$'\033[1m' GREEN=$'\033[32m' YELLOW=$'\033[33m' RED=$'\033[31m' CYAN=$'\033[36m' RESET=$'\033[0m'
else
  BOLD="" GREEN="" YELLOW="" RED="" CYAN="" RESET=""
fi
step() { printf '\n%s==> %s%s\n' "$BOLD$CYAN" "$*" "$RESET"; }
ok()   { printf '  %s✓%s %s\n' "$GREEN" "$RESET" "$*"; }
info() { printf '    %s\n' "$*"; }
warn() {
  printf '  %s!%s %s\n' "$YELLOW" "$RESET" "$*" >&2
  WARNINGS="${WARNINGS}  - $*"$'\n'
}
die() {
  printf '%s✗ %s%s\n' "$RED" "$*" "$RESET" >&2
  exit 1
}
on_error() {
  printf '%s✗ Failed at line %s: %s%s\n' "$RED" "$1" "$BASH_COMMAND" "$RESET" >&2
}
trap 'on_error $LINENO' ERR

have() { command -v "$1" >/dev/null 2>&1; }

# 把 /Users/xxx/... 顯示成 ~/...
tildify() {
  case "$1" in
    "$HOME"/*) printf '~/%s' "${1#"$HOME"/}" ;;
    *) printf '%s' "$1" ;;
  esac
}

# dry-run 時只印出指令，不執行
run() {
  if (( DRY_RUN )); then
    printf '    [dry-run] %s\n' "$*"
  else
    "$@"
  fi
}

usage() {
  sed -n '3,9p' "${BASH_SOURCE[0]}" | sed 's/^# \{0,1\}//'
}

# ---------- 1. 檢查環境 ----------
preflight() {
  step "Preflight"
  [[ "$(uname -s)" == "Darwin" ]] || die "This script is for macOS."
  [[ $EUID -ne 0 ]] || die "Don't run with sudo; it asks for your password when needed."
  local f
  for f in .zshrc .zprofile .gitconfig .tmux.conf .config/nvim/init.lua .config/ghostty/config.ghostty .config/lazygit/config.yml Brewfile; do
    [[ -e "$DOTFILES/$f" ]] || die "Missing $DOTFILES/$f. Is this the Dotfile repo?"
  done
  ok "macOS $(sw_vers -productVersion), repo at $DOTFILES"
  if (( DRY_RUN )); then
    info "Dry run: nothing will be changed."
  fi
}

# ---------- 2. Homebrew ----------
load_brew_env() {
  local b
  for b in /opt/homebrew/bin/brew /usr/local/bin/brew; do
    if [[ -x "$b" ]]; then
      eval "$("$b" shellenv)"
      return 0
    fi
  done
  return 1
}

install_homebrew() {
  step "Homebrew"
  if load_brew_env; then
    ok "$(brew --version 2>/dev/null | awk 'NR == 1')"
    return
  fi
  if (( DRY_RUN )); then
    info "[dry-run] run the official Homebrew installer (also installs Xcode Command Line Tools)"
    return
  fi
  info "Installing Homebrew. It asks for your password and installs Xcode Command Line Tools."
  /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
  load_brew_env || die "Homebrew finished but brew was not found."
  ok "Homebrew installed"
}

install_packages() {
  step "Homebrew packages (Brewfile)"
  if ! have brew; then
    warn "brew not available; skipped Brewfile"
    return
  fi
  if brew bundle check --file="$DOTFILES/Brewfile" --no-upgrade >/dev/null 2>&1; then
    ok "everything in Brewfile is installed"
    return
  fi
  run brew bundle install --file="$DOTFILES/Brewfile" --no-upgrade
}

# ---------- 3. Git 個人資料（~/.gitconfig.local，不進 repo） ----------
setup_git_identity() {
  step "Git identity (~/.gitconfig.local, kept out of the repo)"
  local local_cfg="$HOME/.gitconfig.local" old_cfg="$HOME/.gitconfig" read_from name email

  # 第一次安裝：把原本的 ~/.gitconfig 整份搬成 ~/.gitconfig.local，姓名、Email、簽章設定都保留
  if [[ ! -e "$local_cfg" && -f "$old_cfg" && ! -L "$old_cfg" ]] && ! grep -q 'gitconfig.local' "$old_cfg"; then
    run cp "$old_cfg" "$local_cfg"
    if (( ! DRY_RUN )); then
      ok "copied your existing ~/.gitconfig to ~/.gitconfig.local"
    fi
  fi

  read_from="$local_cfg"
  if [[ ! -e "$read_from" && -f "$old_cfg" ]]; then
    read_from="$old_cfg"
  fi
  name="$(git config --file "$read_from" user.name 2>/dev/null || true)"
  email="$(git config --file "$read_from" user.email 2>/dev/null || true)"
  if [[ -n "$name" && -n "$email" ]]; then
    ok "git user: $name <$email>"
    return
  fi

  if (( DRY_RUN )); then
    info "[dry-run] ask for git user.name / user.email"
    return
  fi
  if [[ -t 0 ]]; then
    if [[ -z "$name" ]]; then
      read -r -p "    Git user.name: " name
    fi
    if [[ -z "$email" ]]; then
      read -r -p "    Git user.email: " email
    fi
  fi
  if [[ -n "$name" ]]; then
    git config --file "$local_cfg" user.name "$name"
  fi
  if [[ -n "$email" ]]; then
    git config --file "$local_cfg" user.email "$email"
  fi
  if [[ -n "$name" && -n "$email" ]]; then
    ok "saved to ~/.gitconfig.local"
  else
    warn "Git name/email not set. Run: git config --file ~/.gitconfig.local user.name \"Your Name\" (and user.email)"
  fi
}

# ---------- 4. Oh My Zsh ----------
clone_if_missing() {
  local url="$1" dest="$2"
  if [[ -d "$dest" ]]; then
    ok "$(tildify "$dest") already present"
    return
  fi
  run git clone --quiet --depth=1 "$url" "$dest"
  if (( ! DRY_RUN )); then
    ok "cloned $(tildify "$dest")"
  fi
}

install_ohmyzsh() {
  step "Oh My Zsh + plugins"
  clone_if_missing https://github.com/ohmyzsh/ohmyzsh.git "$HOME/.oh-my-zsh"
  clone_if_missing https://github.com/zsh-users/zsh-autosuggestions.git "$HOME/.oh-my-zsh/custom/plugins/zsh-autosuggestions"
  clone_if_missing https://github.com/zsh-users/zsh-syntax-highlighting.git "$HOME/.oh-my-zsh/custom/plugins/zsh-syntax-highlighting"
  clone_if_missing https://github.com/Aloxaf/fzf-tab.git "$HOME/.oh-my-zsh/custom/plugins/fzf-tab"
  local login_shell
  login_shell="$(dscl . -read "/Users/$(id -un)" UserShell 2>/dev/null | awk '{print $2}' || true)"
  if [[ "$login_shell" == /* && "$login_shell" != */zsh ]]; then
    warn "Your login shell is $login_shell. Switch to zsh with: chsh -s /bin/zsh"
  fi
}

# ---------- 5. 設定檔連結 ----------
backup() {
  local target="$1" rel="${1#"$HOME"/}"
  run mkdir -p "$(dirname "$BACKUP_DIR/$rel")"
  run mv "$target" "$BACKUP_DIR/$rel"
  info "moved old $(tildify "$target") to $(tildify "$BACKUP_DIR")/$rel"
}

link() {
  local src="$DOTFILES/$1" dst="$2"
  if [[ -L "$dst" && "$(readlink "$dst")" == "$src" ]]; then
    ok "$(tildify "$dst")"
    return
  fi
  if [[ -e "$dst" || -L "$dst" ]]; then
    backup "$dst"
  fi
  if [[ ! -d "$(dirname "$dst")" ]]; then
    run mkdir -p "$(dirname "$dst")"
  fi
  run ln -s "$src" "$dst"
  ok "$(tildify "$dst") -> $src"
}

link_configs() {
  step "Config links"
  link .zshrc "$HOME/.zshrc"
  link .zprofile "$HOME/.zprofile"
  link .gitconfig "$HOME/.gitconfig"
  link .tmux.conf "$HOME/.tmux.conf"
  link .config/nvim "$HOME/.config/nvim"
  # Ghostty 在 macOS 讀這個位置；Cmd+, 開的也是它，所以改設定會直接改到 repo
  link .config/ghostty/config.ghostty "$GHOSTTY_DIR/config.ghostty"
  # 其他 Ghostty 設定檔也會被載入、跟 repo 的設定疊在一起，先移開
  local extra
  for extra in "$GHOSTTY_DIR/config" "$HOME/.config/ghostty/config" "$HOME/.config/ghostty/config.ghostty"; do
    if [[ -e "$extra" || -L "$extra" ]]; then
      backup "$extra"
    fi
  done
  # lazygit 在 macOS 讀這個位置（nvim 裡的 <leader>gg 也會讀）
  link .config/lazygit/config.yml "$HOME/Library/Application Support/lazygit/config.yml"
}

# ---------- 6. Node.js（nvm） ----------
install_node() {
  step "Node.js via nvm (needed by Mason language servers, Prettier, ESLint)"
  export NVM_DIR="$HOME/.nvm"
  if [[ ! -s "$NVM_DIR/nvm.sh" ]]; then
    if (( DRY_RUN )); then
      info "[dry-run] git clone nvm into ~/.nvm and check out the latest release"
      return
    fi
    git clone --quiet https://github.com/nvm-sh/nvm.git "$NVM_DIR"
    local tag
    tag="$(git -C "$NVM_DIR" describe --abbrev=0 --tags --match 'v[0-9]*' "$(git -C "$NVM_DIR" rev-list --tags --max-count=1)")"
    git -C "$NVM_DIR" checkout --quiet "$tag"
    ok "nvm $tag"
  fi
  if (( DRY_RUN )); then
    ok "nvm present"
    return
  fi
  # nvm 不相容 set -eu（而且內部很多指令本來就會回傳非 0），載入和呼叫時暫時關掉
  set +eEu
  trap - ERR
  # shellcheck disable=SC1091
  source "$NVM_DIR/nvm.sh"
  local current
  current="$(nvm version default 2>/dev/null)"
  if [[ -z "$current" || "$current" == "N/A" ]]; then
    nvm install --lts && nvm alias default 'lts/*' >/dev/null
  fi
  nvm use default >/dev/null
  set -eEu
  trap 'on_error $LINENO' ERR
  if have node; then
    ok "node $(node --version)"
  else
    warn "Node.js is not available; Mason tools that need npm will fail"
  fi
}

# ---------- 7. tmux 外掛 ----------
# 列出 .tmux.conf 裡有寫、但 ~/.tmux/plugins 還沒有的外掛
missing_tmux_plugins() {
  local plugins plugin out=""
  plugins="$(sed -nE "s/^[[:space:]]*set(-option)?[[:space:]]+-g[[:space:]]+@plugin[[:space:]]+['\"]([^'\"]+)['\"].*/\2/p" "$DOTFILES/.tmux.conf")"
  for plugin in $plugins; do
    if [[ ! -d "$HOME/.tmux/plugins/${plugin##*/}" ]]; then
      out="$out ${plugin##*/}"
    fi
  done
  printf '%s' "${out# }"
}

install_tmux_plugins() {
  step "tmux plugins (TPM)"
  local tpm="$HOME/.tmux/plugins/tpm" missing
  clone_if_missing https://github.com/tmux-plugins/tpm.git "$tpm"
  missing="$(missing_tmux_plugins)"
  if [[ -z "$missing" ]]; then
    ok "all tmux plugins installed"
    return
  fi
  if (( DRY_RUN )); then
    info "[dry-run] install the missing tmux plugins with TPM"
    return
  fi
  if ! have tmux; then
    warn "tmux not found; skipped plugins"
    return
  fi
  # 用一個暫時的 tmux 伺服器跑 TPM 安裝，不影響你正在用的 tmux
  local sockdir sock pid
  sockdir="$(mktemp -d)"
  sock="$sockdir/tpm"
  tmux -S "$sock" -f /dev/null new-session -d -s tpm-install 'sleep 600'
  tmux -S "$sock" set-environment -g TMUX_PLUGIN_MANAGER_PATH "$HOME/.tmux/plugins/"
  pid="$(tmux -S "$sock" display-message -p '#{pid}')"
  # TPM 從 https://git::@github.com/... clone（使用者 git、空密碼），clone 成功後 git 會叫
  # macOS 鑰匙圈（osxkeychain）把這組空密碼存起來，甚至跳出「找不到鑰匙圈」的視窗。
  # 只對這次安裝把 credential.helper 設成空值（等於清空 helper 清單），不碰你的 git 設定
  if TMUX="$sock,$pid,0" GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=credential.helper GIT_CONFIG_VALUE_0= \
    "$tpm/bin/install_plugins" && [[ -z "$(missing_tmux_plugins)" ]]; then
    ok "tmux plugins installed"
  else
    warn "tmux plugins not installed: $(missing_tmux_plugins). Inside tmux press Ctrl+B then Shift+I to retry."
  fi
  tmux -S "$sock" kill-server 2>/dev/null || true
  rm -rf "$sockdir"
}

# ---------- 8. Neovim ----------
setup_neovim() {
  step "Neovim: plugins, Treesitter parsers, Mason tools"
  if ! have nvim; then
    warn "nvim not found; skipped"
    return
  fi
  if (( DRY_RUN )); then
    info "[dry-run] nvim --headless '+Lazy! restore' +qa   (plugins at the versions in lazy-lock.json)"
    info "[dry-run] nvim --headless '+luafile scripts/nvim-bootstrap.lua'   (parsers + Mason tools)"
    return
  fi
  info "Installing plugins at the versions in lazy-lock.json (first run takes a few minutes)..."
  if nvim --headless "+Lazy! restore" +qa; then
    ok "plugins installed"
  else
    warn "Lazy restore reported errors. Open nvim and run :Lazy to check."
  fi
  info "Installing Treesitter parsers and Mason tools..."
  if (cd "$DOTFILES/scripts" && nvim --headless "+luafile nvim-bootstrap.lua"); then
    ok "parsers and Mason tools installed"
  else
    warn "Some Mason tools failed. Open nvim and run :Mason to check."
  fi
}

# ---------- 9. Claude Code ----------
setup_claude() {
  step "Claude Code"
  if have claude || [[ -x "$HOME/.local/bin/claude" ]]; then
    ok "claude installed"
  elif (( DRY_RUN )); then
    info "[dry-run] curl -fsSL https://claude.ai/install.sh | bash"
  elif curl -fsSL https://claude.ai/install.sh | bash; then
    ok "Claude Code installed"
  else
    warn "Claude Code install failed. See https://code.claude.com/docs"
  fi

  if (( DRY_RUN )); then
    info "[dry-run] add preferredNotifChannel=terminal_bell and env.CLAUDE_CODE_TMUX_TRUECOLOR=1 to ~/.claude/settings.json (existing values are kept)"
    return
  fi
  # 只補上沒設定過的值，不會蓋掉你自己改過的設定
  if ! python3 - "$HOME/.claude/settings.json" <<'PY'
import json, os, sys

path = sys.argv[1]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
before = json.dumps(data, sort_keys=True)
# Claude Code 等你回覆時響鈴：tmux 視窗名稱旁出現紅色鈴鐺、Ghostty 的 Dock 圖示會跳
data.setdefault("preferredNotifChannel", "terminal_bell")
# 在 tmux 裡也用真彩色
data.setdefault("env", {}).setdefault("CLAUDE_CODE_TMUX_TRUECOLOR", "1")
if json.dumps(data, sort_keys=True) != before:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w") as f:
        json.dump(data, f, indent=2, ensure_ascii=False)
        f.write("\n")
    print("  ✓ updated ~/.claude/settings.json")
else:
    print("  ✓ ~/.claude/settings.json already configured")
PY
  then
    warn "Could not update ~/.claude/settings.json (is it valid JSON?)"
  fi
}

# ---------- 結尾 ----------
summary() {
  step "Done"
  if [[ -n "$WARNINGS" ]]; then
    printf '%sWarnings:%s\n%s' "$YELLOW" "$RESET" "$WARNINGS"
  fi
  if [[ -d "$BACKUP_DIR" ]]; then
    info "Old configs were moved to $(tildify "$BACKUP_DIR")"
  fi
  cat <<EOF

  Next steps:
    1. Quit Ghostty (Cmd+Q) and open it again. Every window now starts inside tmux.
    2. Cmd+\` (drop-down terminal) needs Accessibility access:
       System Settings > Privacy & Security > Accessibility > turn on Ghostty.
    3. Run  claude  once to sign in. In a tmux pane next to nvim, type /ide to connect.
    4. Shortcuts: run  cheat  (or press Ctrl+B then Shift+K inside tmux).
    5. Machine-only settings go in ~/.zshrc.local, ~/.zprofile.local, ~/.gitconfig.local.

EOF
}

main() {
  while [[ $# -gt 0 ]]; do
    case "$1" in
      -n | --dry-run) DRY_RUN=1 ;;
      --links | --link-only) LINKS_ONLY=1 ;;
      -h | --help)
        usage
        exit 0
        ;;
      *) die "Unknown option: $1 (see --help)" ;;
    esac
    shift
  done

  preflight
  if (( LINKS_ONLY )); then
    setup_git_identity
    link_configs
    summary
    return
  fi
  install_homebrew
  install_packages
  setup_git_identity
  install_ohmyzsh
  link_configs
  install_node
  install_tmux_plugins
  setup_neovim
  setup_claude
  summary
}

main "$@"
