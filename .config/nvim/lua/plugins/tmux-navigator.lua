-- Ctrl+H/J/K/L 在 Neovim 分割視窗與 tmux 窗格之間無縫移動。
-- tmux 端是 ~/.tmux.conf 裡的 'christoomey/vim-tmux-navigator' 外掛，兩邊都要裝才會生效。
-- LazyVim 預設的 <C-h/j/k/l> 只能在 nvim 視窗之間移動，這裡用同樣的按鍵取代它。
return {
  {
    "christoomey/vim-tmux-navigator",
    cmd = {
      "TmuxNavigateLeft",
      "TmuxNavigateDown",
      "TmuxNavigateUp",
      "TmuxNavigateRight",
      "TmuxNavigatePrevious",
    },
    keys = {
      { "<c-h>", "<cmd>TmuxNavigateLeft<cr>", desc = "Go to Left Window / tmux Pane" },
      { "<c-j>", "<cmd>TmuxNavigateDown<cr>", desc = "Go to Lower Window / tmux Pane" },
      { "<c-k>", "<cmd>TmuxNavigateUp<cr>", desc = "Go to Upper Window / tmux Pane" },
      { "<c-l>", "<cmd>TmuxNavigateRight<cr>", desc = "Go to Right Window / tmux Pane" },
      { "<c-\\>", "<cmd>TmuxNavigatePrevious<cr>", desc = "Go to Previous Window / tmux Pane" },
    },
  },
}
