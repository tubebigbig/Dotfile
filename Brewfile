# install.sh 會執行：brew bundle install --file=~/Dotfile/Brewfile --no-upgrade
# （已經裝好的不會重裝、也不會強制升級）

# 終端機工作流程
brew "tmux"
brew "neovim"
brew "lazygit"
brew "gh"

# LazyVim 需要的搜尋 / 解析工具
brew "ripgrep"
brew "fd"
brew "fzf"
brew "tree-sitter-cli"

# 命令列小工具：git diff 高亮、看檔案、列檔案、跳資料夾
brew "git-delta"
brew "bat"
brew "eza"
brew "zoxide"

# App 與字型：已經手動裝過的就跳過（不然 brew 會因為檔案已存在而失敗）
cask "ghostty" unless File.exist?("/Applications/Ghostty.app")
cask "font-iosevka-nerd-font" if Dir.glob(["#{Dir.home}/Library/Fonts/IosevkaNerdFont*", "/Library/Fonts/IosevkaNerdFont*"]).empty?
