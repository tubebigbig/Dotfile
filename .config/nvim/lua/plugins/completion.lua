-- 自動補全（LazyVim 用的是 blink.cmp）：Tab 選候選，Markdown / git commit 裡可以打 emoji

local function has_words_before()
  local line, col = unpack(vim.api.nvim_win_get_cursor(0))
  return col ~= 0 and vim.api.nvim_buf_get_lines(0, line - 1, line, true)[1]:sub(col, col):match("%s") == nil
end

return {
  {
    "saghen/blink.cmp",
    dependencies = { "moyiz/blink-emoji.nvim" },
    opts = {
      keymap = {
        -- Enter 確認選中的候選
        preset = "enter",
        -- Tab / Shift+Tab：選下一個 / 上一個候選；沒有選單時跳到下一個 snippet 欄位，
        -- 游標前面是字時按 Tab 會叫出補全選單，否則就是一般的 Tab
        ["<Tab>"] = {
          "select_next",
          "snippet_forward",
          function(cmp)
            if has_words_before() then
              return cmp.show()
            end
          end,
          "fallback",
        },
        ["<S-Tab>"] = { "select_prev", "snippet_backward", "fallback" },
      },
      sources = {
        default = { "emoji" },
        providers = {
          emoji = {
            module = "blink-emoji",
            name = "Emoji",
            score_offset = 15,
            opts = { insert = true },
            -- 只在 Markdown / git commit / 純文字裡啟用：寫程式打 ":" 時不會跳出 emoji
            enabled = function()
              return vim.tbl_contains({ "markdown", "gitcommit", "text" }, vim.bo.filetype)
            end,
          },
        },
      },
    },
  },
}
