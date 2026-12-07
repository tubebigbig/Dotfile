-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- 用 `nvim 檔案` 開啟時，在左邊開 nvim-tree 並定位到該檔案（游標留在檔案上）
-- 不帶參數開 nvim 時保留 LazyVim 的開始畫面；`nvim .` 由 nvim-tree 自己接手。
-- 註：不帶參數時這個檔案會在 VimEnter 之後才載入，所以要先看 vim_did_enter
local function open_tree_for_startup_file()
  if vim.fn.argc(-1) == 0 then
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local name = vim.api.nvim_buf_get_name(buf)
  -- 唯讀開啟（nvim -R、cheat 指令）時只是看文件，不開檔案樹
  if vim.bo[buf].buftype ~= "" or name == "" or vim.bo[buf].readonly or vim.fn.isdirectory(name) == 1 then
    return
  end
  require("nvim-tree.api").tree.toggle({ find_file = true, focus = false })
end

if vim.v.vim_did_enter == 1 then
  open_tree_for_startup_file()
else
  vim.api.nvim_create_autocmd("VimEnter", { once = true, callback = open_tree_for_startup_file })
end

-- Twig：存檔時不自動格式化（twig-cs-fixer 會把整份檔案重排，diff 會變很大）
-- 需要時手動按 <leader>cf 格式化
vim.api.nvim_create_autocmd("FileType", {
  pattern = "twig",
  callback = function(ev)
    vim.b[ev.buf].autoformat = false
  end,
})
