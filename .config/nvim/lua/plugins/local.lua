-- 本機設定：~/.nvim.local.lua（不在 git 裡）回傳一份 lazy.nvim spec，例如換主題、加外掛
-- 檔案有錯時只跳一則錯誤通知，nvim 照常啟動
local path = vim.fn.expand("~/.nvim.local.lua")
if not vim.uv.fs_stat(path) then
  return {}
end
local ok, spec = pcall(dofile, path)
if not ok then
  -- lazy.nvim 有時一次啟動會讀 spec 兩次，同一輪只通知一次
  if not vim.g.nvim_local_error_pending then
    vim.g.nvim_local_error_pending = true
    vim.schedule(function()
      vim.g.nvim_local_error_pending = nil
      vim.notify("~/.nvim.local.lua: " .. tostring(spec), vim.log.levels.ERROR)
    end)
  end
  return {}
end
return spec or {}
