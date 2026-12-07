return {
  {
    "folke/snacks.nvim",
    opts = {
      -- 在 Ghostty 裡直接看圖片：開啟 .png 等圖檔會顯示圖片；
      -- Markdown 裡游標移到圖片連結上會跳出預覽視窗（不在內文直接展開，避免版面跳動）
      -- 透過 tmux 也能顯示（~/.tmux.conf 已開 allow-passthrough）；非 PNG 格式需要 `brew install imagemagick`
      image = {
        enabled = true,
        doc = { inline = false, float = true },
      },
      picker = {
        win = {
          input = {
            keys = {
              -- 1. 強制讓 Ctrl+w 在 Picker 裡是「跳轉到預覽區」而非「刪除單字」
              ["<C-w>"] = { "focus_preview", mode = { "i", "n" } },
              -- 2. 如果你覺得 Tab 更順手，也可以用這個
              ["<Tab>"] = { "focus_next", mode = { "i", "n" } },
            },
          },
          preview = {
            keys = {
              -- 在預覽區時，按 Ctrl+w 跳回輸入框
              ["<C-w>"] = { "focus_input", mode = { "i", "n" } },
            },
          },
        },
      },
    },
  },
}
