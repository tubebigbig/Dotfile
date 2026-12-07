# 由 Dotfile repo 管理（install.sh 會把 ~/.zprofile 連到這個檔案）
# 只屬於這台電腦的登入設定請放 ~/.zprofile.local（例如 export NO_TMUX=1 關掉自動進 tmux）

# Claude Code 等工具裝在 ~/.local/bin
export PATH="$HOME/.local/bin:${PATH}"

# Homebrew（Apple Silicon 在 /opt/homebrew，Intel 在 /usr/local）
if [[ -x /opt/homebrew/bin/brew ]]; then
  eval "$(/opt/homebrew/bin/brew shellenv)"
elif [[ -x /usr/local/bin/brew ]]; then
  eval "$(/usr/local/bin/brew shellenv)"
fi

[[ -r "$HOME/.zprofile.local" ]] && source "$HOME/.zprofile.local"
true
