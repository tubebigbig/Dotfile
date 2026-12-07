return {
  {
    "folke/tokyonight.nvim",
    lazy = true,
    opts = { style = "night" },
  },
  -- 備用的亮色主題：平常不載入，~/.nvim.local.lua 選用時才會載入
  { "sainnhe/everforest", lazy = true },
}
