-- 檔案樹（nvim-tree）：<leader>e 開關、<leader>E 定位到目前檔案
return {
  {
    "nvim-tree/nvim-tree.lua",
    version = "*",
    lazy = false,
    init = function()
      -- 必須在啟動最早期關掉 netrw，nvim-tree 才能接手 `nvim 資料夾`
      vim.g.loaded_netrw = 1
      vim.g.loaded_netrwPlugin = 1
    end,
    keys = {
      { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "File Tree (nvim-tree)" },
      { "<leader>E", "<cmd>NvimTreeFindFile<cr>", desc = "Reveal File in Tree" },
    },
    opts = {
      -- 切換檔案時自動在樹裡定位
      update_focused_file = { enable = true },
      view = { width = 34 },
      renderer = {
        -- 只有一個子資料夾的路徑會合併顯示，例如 src/components/ui
        group_empty = true,
        -- 有 git 變更的檔名會變色（像 VS Code）
        highlight_git = "name",
      },
      -- 在樹裡顯示 LSP 錯誤 / 警告圖示，資料夾也會顯示
      diagnostics = { enable = true, show_on_dirs = true },
      filters = {
        -- 顯示 .env、.github 等點開頭的檔案，在樹裡按 H 可以切換
        dotfiles = false,
        -- 被 .gitignore 排除的檔案（node_modules、dist…）預設隱藏，按 I 可以切換
        git_ignored = true,
      },
    },
  },
  -- LazyVim 預設的 <leader>e / <leader>E 是 Snacks 檔案總管，改給 nvim-tree
  -- （Snacks 檔案總管仍然可以用 <leader>fe 開啟）
  {
    "folke/snacks.nvim",
    keys = {
      { "<leader>e", false },
      { "<leader>E", false },
    },
  },
}
