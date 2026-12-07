-- 讓 LazyVim 補齊 VS Code 有、但 LazyVim 預設沒有的 IDE 功能
-- （語言、除錯、測試、Claude Code 等大項目是在 lazyvim.json 的 extras 裡開啟）

return {
  -- ===================================================================
  --  Claude Code ↔ Neovim（ai.claudecode extra）
  --  LazyVim 預設要按下 <leader>a… 才載入；改成開 nvim 就啟動連線服務，
  --  這樣在旁邊 tmux 窗格跑的 claude 直接打 /ide 就能連上這個 nvim：
  --  Claude 會看到你目前的檔案和選取範圍，它要改的檔案會在 nvim 裡以 diff 呈現，
  --  <leader>aa 接受、<leader>ad 拒絕；也可以 <leader>ac 在 nvim 右側直接開 Claude
  -- ===================================================================
  {
    "coder/claudecode.nvim",
    event = "VeryLazy",
  },

  -- ===================================================================
  --  Hover（K）：游標下沒有資訊時安靜不動作，不再跳「No information available」通知
  --  （像 VS Code：滑到沒東西的地方就什麼都不顯示）。noice 接管了 hover，
  --  而且每個語言伺服器各跳一次，所以 tsx 裡常常一次跳兩個
  -- ===================================================================
  {
    "folke/noice.nvim",
    optional = true,
    opts = {
      lsp = {
        hover = { silent = true },
      },
    },
  },

  -- ===================================================================
  --  測試：Vitest（Vite 專案）
  --  <leader>tt 跑整個檔案、<leader>tr 跑游標所在的測試、<leader>ts 測試總覽、
  --  <leader>to 看輸出、<leader>tw 監看模式；測試結果直接標在程式碼旁邊
  -- ===================================================================
  {
    "nvim-neotest/neotest",
    optional = true,
    dependencies = { "marilari88/neotest-vitest" },
    opts = {
      adapters = {
        ["neotest-vitest"] = {},
      },
    },
  },

  -- ===================================================================
  --  Git：Diffview，像 VS Code 的「原始檔控制」差異檢視
  --  特別適合在 Claude Code 改完一堆檔案後，一次逐檔審查所有變更
  --  <leader>gv 開關「所有未提交變更」、<leader>gV 目前檔案的歷史；在 Diffview 裡按 q 關閉
  -- ===================================================================
  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory", "DiffviewToggleFiles" },
    keys = {
      {
        "<leader>gv",
        function()
          if next(require("diffview.lib").views) == nil then
            vim.cmd("DiffviewOpen")
          else
            vim.cmd("DiffviewClose")
          end
        end,
        desc = "Review Changes (Diffview)",
      },
      { "<leader>gV", "<cmd>DiffviewFileHistory %<cr>", desc = "File History (Diffview)" },
    },
    opts = {
      enhanced_diff_hl = true,
      keymaps = {
        view = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
        file_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
        file_history_panel = { { "n", "q", "<cmd>DiffviewClose<cr>", { desc = "Close Diffview" } } },
      },
    },
  },

  -- ===================================================================
  --  TypeScript：整個專案型別檢查（VS Code 的「問題」面板）
  --  vtsls 只會檢查開著的檔案；<leader>ct 會跑 tsc --noEmit，把整個專案的錯誤列在 Trouble 清單裡
  -- ===================================================================
  {
    "dmmulroy/tsc.nvim",
    cmd = "TSC",
    keys = {
      { "<leader>ct", "<cmd>TSC<cr>", desc = "Type-check Project (tsc)" },
    },
    opts = {
      use_trouble_qflist = true,
      auto_close_qflist = true,
    },
  },

  -- ===================================================================
  --  Twig：不用 twigcs 檢查器（Mason 上的版本裝不起來，每次開 .twig 都會跳錯誤）。
  --  錯誤提示由 twiggy 語言伺服器提供，格式化用 <leader>cf（twig-cs-fixer）
  -- ===================================================================
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = function(_, opts)
      if opts.linters_by_ft then
        opts.linters_by_ft.twig = nil
      end
    end,
  },
  {
    "mason-org/mason.nvim",
    opts = function(_, opts)
      opts.ensure_installed = vim.tbl_filter(function(tool)
        if tool == "twigcs" then
          return false
        end
        -- twig-cs-fixer 需要 PHP；沒裝 PHP 的電腦就跳過，避免 Mason 每次啟動都安裝失敗
        if tool == "twig-cs-fixer" and vim.fn.executable("php") == 0 then
          return false
        end
        return true
      end, opts.ensure_installed or {})
    end,
  },

  -- ===================================================================
  --  Markdown 檢查：關掉「每行最多 80 字」規則（MD013），不然文件跟表格到處都是警告
  --  規則設定檔：~/.config/nvim/.markdownlint-cli2.yaml
  -- ===================================================================
  {
    "mfussenegger/nvim-lint",
    optional = true,
    opts = {
      linters = {
        ["markdownlint-cli2"] = {
          args = { "--config", vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml", "-" },
        },
      },
    },
  },
  {
    "stevearc/conform.nvim",
    optional = true,
    opts = {
      formatters = {
        ["markdownlint-cli2"] = {
          prepend_args = { "--config", vim.fn.stdpath("config") .. "/.markdownlint-cli2.yaml" },
        },
      },
    },
  },
}
