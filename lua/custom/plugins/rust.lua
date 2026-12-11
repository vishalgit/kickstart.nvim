vim.pack.add { 'https://github.com/mrcjkb/rustaceanvim' }
vim.pack.add { 'https://github.com/saecki/crates.nvim' }
require('crates').setup {
  lsp = { enabled = true, actions = true, completion = true, hover = true },
}
vim.g.rustaceanvim = {
  server = {
    default_settings = {
      ['rust-analyzer'] = {
        check = { command = 'clippy' },
        cargo = {
          allFeatures = true,
          targetDir = true,
        },
        procMacro = { ignored = { leptos_macro = { 'server' } } },
      },
    },
  },
}

local conform = require 'conform'
conform.formatters_by_ft.rust = { 'rustfmt', 'leptosfmt' }
conform.formatters.leptosfmt = {
  command = 'leptosfmt',
  args = { '--stdin', '-' },
  stdin = true,
  ---@diagnostic disable-next-line: need-check-nil
  condition = function() return vim.fn.executable 'leptosfmt' == 1 end,
}
-- vim: sts=2 ts=2 sw=2 et
