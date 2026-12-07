-- install.sh 用：在 headless nvim 裡把 LazyVim 需要的 Treesitter 解析器和 Mason 工具一次裝好
-- （平常第一次開檔案時才會在背景慢慢裝，新電腦先裝好就不用等）
--
-- 用法：nvim --headless "+luafile nvim-bootstrap.lua"
-- 結束代碼：0 = 全部裝好；1 = 有 Mason 工具沒裝起來（會列出名稱）

local function log(...)
  io.stdout:write(table.concat(vim.tbl_map(tostring, { ... }), " ") .. "\n")
end

local function finish(code)
  vim.schedule(function()
    vim.cmd(code == 0 and "qa!" or ("cquit " .. code))
  end)
end

-- Treesitter（nvim-treesitter main 分支：需要 tree-sitter CLI 和 C 編譯器）
local function install_parsers()
  local ok, ts = pcall(require, "nvim-treesitter")
  if not ok or type(ts.install) ~= "function" then
    log("treesitter: nvim-treesitter (main) not available, skipped")
    return
  end
  local langs = LazyVim.opts("nvim-treesitter").ensure_installed or {}
  log("treesitter: ensuring " .. #langs .. " parsers")
  local ok_install, err = pcall(function()
    ts.install(langs, { summary = true }):wait(600000)
  end)
  io.stdout:write("\n")
  if not ok_install then
    log("treesitter: " .. tostring(err))
  end
end

-- Mason：LazyVim extras 要的工具（mason.nvim 的 ensure_installed）
-- 加上所有啟用中語言伺服器對應的 Mason 套件
local function wanted_mason_packages()
  local want = {}
  for _, tool in ipairs(LazyVim.opts("mason.nvim").ensure_installed or {}) do
    want[tool] = true
  end
  local ok_map, map = pcall(function()
    return require("mason-lspconfig").get_mappings().lspconfig_to_package
  end)
  for name, cfg in pairs(LazyVim.opts("nvim-lspconfig").servers or {}) do
    if name ~= "*" and type(cfg) == "table" and cfg.enabled ~= false and cfg.mason ~= false and ok_map and map[name] then
      want[map[name]] = true
    end
  end
  local names = vim.tbl_keys(want)
  table.sort(names)
  return names
end

local function install_mason_tools()
  require("lazy").load({ plugins = { "mason.nvim", "nvim-lspconfig", "mason-lspconfig.nvim" } })
  local registry = require("mason-registry")
  local names = wanted_mason_packages()
  log("mason: ensuring " .. #names .. " tools: " .. table.concat(names, " "))

  registry.refresh(function()
    for _, name in ipairs(names) do
      local ok, pkg = pcall(registry.get_package, name)
      if not ok then
        log("mason: unknown package " .. name)
      elseif not pkg:is_installed() and not pkg:is_installing() then
        log("mason: installing " .. name)
        pkg:install()
      end
    end
  end)

  local started, timer = vim.uv.now(), vim.uv.new_timer()
  timer:start(3000, 3000, vim.schedule_wrap(function()
    local pending = {}
    for _, name in ipairs(names) do
      local ok, pkg = pcall(registry.get_package, name)
      if ok and not pkg:is_installed() then
        table.insert(pending, name)
      end
    end
    if #pending == 0 then
      timer:stop()
      log("mason: all tools installed")
      finish(0)
    elseif vim.uv.now() - started > 900000 then
      timer:stop()
      log("mason: not installed: " .. table.concat(pending, " "))
      finish(1)
    end
  end))
end

vim.defer_fn(function()
  install_parsers()
  -- 開一個暫存的 .ts 檔，觸發 LazyVim 載入 LSP / Mason 相關外掛
  vim.cmd("edit " .. vim.fn.fnameescape(vim.fn.tempname() .. ".ts"))
  vim.defer_fn(install_mason_tools, 3000)
end, 500)
