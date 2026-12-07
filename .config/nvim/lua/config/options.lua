-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here
vim.g.lazyvim_rust_diagnostics = "rust-analyzer"

-- Prettier 只在專案裡有 prettier 設定檔時才格式化，
-- 避免存檔時把沒用 Prettier 的專案整份重排
vim.g.lazyvim_prettier_needs_config = true
