# =====================================================
#  zsh 設定（由 Dotfile repo 管理，install.sh 會把 ~/.zshrc 連到這個檔案）
#  只屬於這台電腦的設定（公司專案路徑、私人 token…）請放 ~/.zshrc.local，不會進 git
#  快捷鍵總覽：cheat（或在 tmux 裡按 Ctrl+B 然後 Shift+K）
# =====================================================

# PATH 不重複（每開一個 tmux 窗格都會再載入一次這個檔案）
typeset -U path PATH

# Dotfile repo 的位置：從 ~/.zshrc 這個連結反查；tmux 的 Ctrl+B K 跟 cheat 指令會用到
# 必須在下面「自動進入 tmux」之前 export，tmux 伺服器才會繼承到
export DOTFILES="${${(%):-%x}:A:h}"
[[ -f "$DOTFILES/CHEATSHEET.md" ]] || export DOTFILES="$HOME/Dotfile"

# =====================================================
#  Ghostty 自動進入 tmux（每個 Ghostty 視窗 = 一個 tmux 工作階段）
#  - 有沒人在用的 tmux 工作階段就接回去，沒有就開一個新的
#  - 已經在 tmux 裡、SSH 連線、Claude Code 執行的 shell、非互動 shell 都不會觸發
#  - 放在檔案最上面：外層 shell 不用先載入 oh-my-zsh / nvm，開新視窗更快
#  - 不想要自動進 tmux：在 ~/.zprofile.local 加上 export NO_TMUX=1
# =====================================================
if [[ "$TERM_PROGRAM" == "ghostty" && -z "$TMUX" && -z "$NO_TMUX" && -z "$CLAUDECODE" \
      && -z "$SSH_CONNECTION" && -o interactive && -t 0 && -t 1 ]] && (( $+commands[tmux] )); then
  _tmux_detached=$(tmux list-sessions -F '#{session_attached} #{session_name}' 2>/dev/null \
    | awk '$1 == 0 { sub(/^0 /, ""); print; exit }')
  if [[ -n "$_tmux_detached" ]]; then
    exec tmux -u attach-session -t "=$_tmux_detached"
  else
    exec tmux -u new-session
  fi
fi

# =====================
#  Oh My Zsh
# =====================
export ZSH="$HOME/.oh-my-zsh"
ZSH_THEME="robbyrussell"
# 自動補全的灰色提示字：預設 fg=8 在 TokyoNight 配色裡幾乎跟背景同色、看不到，改用較亮的 #737aa2
ZSH_AUTOSUGGEST_HIGHLIGHT_STYLE='fg=#737aa2'
# fzf-tab 要在 zsh-autosuggestions 前面；zsh-syntax-highlighting 官方建議放最後，才能幫其他外掛的指令上色
plugins=(
  git
  fzf-tab
  zsh-autosuggestions
  zsh-syntax-highlighting
)
[[ -r "$ZSH/oh-my-zsh.sh" ]] && source "$ZSH/oh-my-zsh.sh"

# fzf-tab：Tab 補全變成可搜尋的選單（打字過濾、Enter 選取、< > 切換分組）
# 配色跟著 FZF_DEFAULT_OPTS；cd 時用 eza 預覽資料夾，nvim / bat 時用 bat 預覽檔案
zstyle ':completion:*' menu no
zstyle ':completion:*:descriptions' format '[%d]'
zstyle ':completion:*:git-checkout:*' sort false
zstyle ':fzf-tab:*' use-fzf-default-opts yes
zstyle ':fzf-tab:*' switch-group '<' '>'
zstyle ':fzf-tab:complete:(cd|z|ll|lt|eza):*' fzf-preview 'eza -1 --color=always --icons=always $realpath'
zstyle ':fzf-tab:complete:(nvim|vim|bat|cat|less):*' fzf-preview \
  '[[ -d $realpath ]] && eza -1 --color=always --icons=always $realpath || bat --color=always --style=numbers --line-range=:200 $realpath'

# 編輯器：SSH 進來用 vim，本機用 nvim
if [[ -n $SSH_CONNECTION ]]; then
  export EDITOR='vim'
else
  export EDITOR='nvim'
fi

# =====================
#  Aliases
# =====================
# ll / lt：用 eza 列檔案（多 git 狀態和圖示；lt 是兩層樹狀）；沒裝 eza 就用 ls
if (( $+commands[eza] )); then
  alias ll="eza -al --git --icons=auto --group-directories-first"
  alias lt="eza --tree --level=2 --icons=auto --git-ignore"
else
  alias ll="ls -al"
fi
alias vim="nvim"
alias grep="grep --color=auto -n"
alias glg="git lg"
# 推到主分支（main 或 master）
alias gpm='git push origin $(git_main_branch)'
# 刪掉 macOS 在外接硬碟留下的 ._ 檔案
alias rmDashFile="find . -type f -name '._*' -delete"

# =====================
#  工具路徑
# =====================
# Dotfile 附的小工具（cheat）
path=("$DOTFILES/bin" $path)
# Claude Code 等工具
path=("$HOME/.local/bin" $path)

# nvm（Node.js 版本管理；Mason 的語言伺服器、Prettier 都要 Node）
# 載入 nvm 本體要 0.5 秒，所以開 shell 時只把預設版本的 node 放進 PATH，第一次打 nvm 才真的載入
export NVM_DIR="$HOME/.nvm"
if [[ -s "$NVM_DIR/nvm.sh" ]]; then
  # 跟著 nvm 的 alias 找預設版本（例如 default -> lts/* -> lts/jod -> v22.x），找不到就用裝過的最新版
  _nvm_v=default
  for _i in 1 2 3 4 5; do
    [[ -r "$NVM_DIR/alias/$_nvm_v" ]] && _nvm_v=$(<"$NVM_DIR/alias/$_nvm_v")
  done
  _nvm_bins=("$NVM_DIR"/versions/node/v${_nvm_v#v}*/bin(N/nOn) "$NVM_DIR"/versions/node/v*/bin(N/nOn))
  (( $#_nvm_bins )) && path=("$_nvm_bins[1]" $path)
  unset _i _nvm_v _nvm_bins
  nvm() {
    unfunction nvm
    source "$NVM_DIR/nvm.sh"
    [[ -s "$NVM_DIR/bash_completion" ]] && source "$NVM_DIR/bash_completion"
    nvm "$@"
  }
fi

# fzf：Ctrl+R 模糊搜尋指令紀錄、Ctrl+T 插入檔案路徑、Option+C 跳到資料夾、nvim **<Tab>
# Ctrl+T 用 bat 預覽檔案內容，Option+C 用 eza 預覽資料夾
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {} 2>/dev/null'"
export FZF_ALT_C_OPTS="--preview 'eza --tree --level=2 --color=always --icons=always {}'"
(( $+commands[fzf] )) && source <(fzf --zsh)

# zoxide：z <關鍵字> 跳到常去的資料夾（例如 z baha），zi 用選單挑
(( $+commands[zoxide] )) && eval "$(zoxide init zsh)"

# 這台電腦專屬的設定（常用資料夾 alias、其他工具的 PATH…；不進 git）
[[ -r "$HOME/.zshrc.local" ]] && source "$HOME/.zshrc.local"
true
