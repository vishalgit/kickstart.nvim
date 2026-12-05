-- lua/custom/plugins/php.lua
-- PHP , Wordpress, Laravel support in one file
-- 1. Tools from Mason
local registry = require 'mason-registry'
registry.refresh(function()
  for _, name in ipairs { 'intelephense', 'php-debug-adapter', 'laravel_lsp', 'blade-formatter' }
  do
    local ok, pkg = pcall(registry.get_package, name)
    if ok and not pkg:is_installed() then
      vim.notify('mason: installing ' .. name)
      pkg:install()
    end
  end
end)

-- 2. LSP
local php_version = vim.fn.executable 'php' == 1 and vim.trim(vim.fn.system { 'php', '-r', 'echo PHP_VERSION;' }) or nil 
---@diagnostic disable-next-line: unnecessary-if
if php_version and not php_version:match '^%d+%.%d+%.%d+' then php_version = nil end
local capabilities = require('blink.cmp').get_lsp_capabilities()
vim.lsp.config('intelephense', {
  capabilities = capabilities,
  init_options = {
    ---@diagnostic disable-next-line: redundant-parameter
    globalStoragePath = vim.fn.stdpath('cache') .. '/intelephense',
  },
  settings = {
    intelephense = {
      telemetry = { enabled = false},
      environment = { phpVersion = php_version },
      files = { maxSize = 5000000 },
    },
  },
})
vim.lsp.enable 'intelephense'

vim.lsp.config('laravel_lsp', {
  capabilities = capabilities,
  init_options = { memoryLimit = '512M' },
})
vim.lsp.enable 'laravel_lsp'

-- 3. Emmet Abbreviation
local emmet = vim.lsp.config.emmet_ls or {}
local emmet_filetypes = vim.deepcopy(emmet.filetypes or {})
for _, ft in ipairs {'php', 'blade'} do
  if not vim.list_contains(emmet_filetypes, ft) then
    table.insert(emmet_filetypes, ft)
  end
end
vim.lsp.config('emmet_ls', {
  filetypes = emmet_filetypes,
})

-- 4. Treesitter
require('nvim-treesitter').install { 'php', 'php_only', 'phpdoc', 'blade' }

-- 5. Linting
local lint = require 'lint'
lint.linters_by_ft.php = { 'php' }

local function has_local(bin)
  return vim.uv.fs_stat(vim.fn.getcwd() .. '/vendor/bin/' .. bin) ~= nil
end
vim.api.nvim_create_autocmd({'BufEnter', 'BufWritePost', 'InsertLeave' }, {
  group = vim.api.nvim_create_augroup('php-lint', { clear = true }),
  pattern = '*.php',
  callback = function(args)
    ---@diagnostic disable-next-line: unnecessary-if
    if vim.bo.filetype ~= 'php' or not vim.api.nvim_get_option_value('modifiable', { buf = args.buf }) then return end
    if has_local 'phpcs' then lint.try_lint 'phpcs' end
    if args.event == 'BufWritePost' and has_local 'phpstan' then lint.try_lint 'phpstan' end
  end,
})

-- 6. Formatting
local conform = require 'conform'
conform.formatters_by_ft.php = { 'pint', 'phpcbf', stop_after_first = true }
conform.formatters_by_ft.blade = { 'blade-formatter' }
conform.formatters.pint = {
  condition = function() return has_local 'pint' end,
}
conform.formatters.phpcbf = {
  condition = function() return has_local 'phpcbf' end,
}

vim.g.php_format_on_save = true

vim.api.nvim_create_autocmd('BufWritePre', {
  group = vim.api.nvim_create_augroup('php-format', { clear = true }),
  pattern = '*.php',
  callback = function(args)
    ---@diagnostic disable-next-line: unnecessary-if
    if vim.g.php_format_on_save then conform.format {
      bufnr = args.buf,
      timeout_ms = 3000,
    } end
  end,
})
vim.keymap.set('n', '<leader>tp', function()
  vim.g.php_format_on_save = not vim.g.php_format_on_save
  vim.notify('Php format on save: ' .. (vim.g.php_format_on_save and 'on' or 'off'))
end, { desc = '[T]oggle [P]hp format on save'})

-- 7. Debugging
local dap = require 'dap'
dap.adapters.php = {
  type = 'executable',
  command = vim.fn.stdpath 'data' .. '/mason/bin/php-debug-adapter',
}
dap.configurations.php = {
  {
    type = 'php',
    request = 'launch',
    name = 'Listen for Xdebug (browser, wp-cli, artisan serve)',
    port = 9003,
  },
  {
    type = 'php',
    request = 'launch',
    name = 'Run current script',
    program = '${file}',
    cwd = '${fileDirname}',
    port = 0, -- random port; the adapter passes it to php
    runtimeExecutable = 'php',
  },
  {
    type = 'php',
    request = 'launch',
    name = 'Laravel: artisan command',
    program = '${workspaceFolder}/artisan',
    cwd = '${workspaceFolder}',
    args = function() return vim.split(vim.fn.input 'php artisan ', '%s+', { trimempty = true }) end,
    port = 0,
    runtimeExecutable = 'php',
  },
  {
    type = 'php',
    request = 'launch',
    name = 'Laravel: tests in current file (Pest or PHPUnit)',
    program = function()
      local pest = vim.fn.getcwd() .. '/vendor/bin/pest'
      return vim.uv.fs_stat(pest) and pest or vim.fn.getcwd() .. '/vendor/bin/phpunit'
    end,
    args = { '${file}' },
    cwd = '${workspaceFolder}',
    port = 0,
    runtimeExecutable = 'php',
  },
}
vim.keymap.set('n', '<leader>dq', function() dap.terminate() end, { desc = '[D]ebug: [Q]uit session' })

-- 7. Laravel: Artisan from Neovim -------------------------------------------
local function artisan_root() return vim.fs.root(0, 'artisan') end

local artisan_cache = {}
local function artisan_commands(root)
  if not artisan_cache[root] then
    local out = vim.system({ 'php', 'artisan', 'list', '--format=json' }, { cwd = root, text = true }):wait()
    local ok, data = pcall(vim.json.decode, out.stdout or '')
    artisan_cache[root] = ok and vim.tbl_map(function(c) return c.name end, data.commands or {}) or {}
  end
  return artisan_cache[root]
end

--- Runs `php artisan <args>` in a terminal split at the project root.
local function artisan(args, interactive)
  local root = artisan_root()
  if not root then
    vim.notify('Not in a Laravel project (no artisan file found)', vim.log.levels.WARN)
    return
  end
  vim.cmd 'botright 15new'
  vim.fn.jobstart(vim.list_extend({ 'php', 'artisan' }, args), { cwd = root, term = true })
  if interactive then vim.cmd 'startinsert' end
end

vim.api.nvim_create_user_command('Artisan', function(opts) artisan(opts.fargs, opts.bang) end, {
  nargs = '+',
  bang = true, -- :Artisan! opens it in insert mode, for prompts
  desc = 'Run php artisan in a terminal split',
  complete = function(arglead, cmdline)
    local root = artisan_root()
    if not root or #vim.split(cmdline, '%s+') > 2 then return {} end
    return vim.tbl_filter(function(name) return vim.startswith(name, arglead) end, artisan_commands(root))
  end,
})

vim.keymap.set('n', '<leader>la', ':Artisan ', { desc = '[L]aravel [A]rtisan command' })
vim.keymap.set('n', '<leader>lr', function() artisan { 'route:list' } end, { desc = '[L]aravel [R]oute list' })
vim.keymap.set('n', '<leader>lt', function() artisan({ 'tinker' }, true) end, { desc = '[L]aravel [T]inker' })
