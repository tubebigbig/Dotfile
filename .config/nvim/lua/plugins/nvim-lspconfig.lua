return {
  "neovim/nvim-lspconfig",
  opts = {
    servers = {
      tailwindcss = {
        settings = {
          tailwindCSS = {
            -- lint = {
            --   invalidApply = false,
            -- },
            classAttributes = { "class", "className", "class:list" },
            experimental = {
              classRegex = {
                { "cn\\(([^)]*)\\)", "[\"']([^\"']*)[\"']" },
                { "twMerge\\(([^)]*)\\)", "[\"']([^\"']*)[\"']" },
                { "clsx\\(([^)]*)\\)", "[\"']([^\"']*)[\"']" },
                { "classes \\=([^;]*);", "'([^']*)'" },
                { "classes \\=([^;]*);", '"([^"]*)"' },
                { "classes \\=([^;]*);", "\\`([^\\`]*)\\`" },
                { "Classes \\=([^;]*);", "'([^']*)'" },
                { "Classes \\=([^;]*);", '"([^"]*)"' },
                { "Classes \\=([^;]*);", "\\`([^\\`]*)\\`" },
              },
            },
          },
        },
      },
      cssls = {
        settings = {
          css = {
            validate = true,
            lint = {
              unknownAtRules = "ignore",
            },
          },
          scss = {
            validate = true,
            lint = {
              unknownAtRules = "ignore",
            },
          },
        },
      },
    },
  },
}
