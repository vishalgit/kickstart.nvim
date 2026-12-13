-- lua/custom/plugins/web.lua
-- JS/TS, HTML, CSS/SCSS, JSON: LSPs, tools, formatters, linters, parsers, helpers

require 'kickstart.plugins.lint' -- nvim lint must be added first

-- 1. Tools from Mason
require('custom.mason').ensure {
  'typescript-language-server',
  'html-lsp',
  'css-lsp',
  'emmet-ls',
  'oxlint',
  'json-lsp',
  'prettierd',
  'stylelint',
  'markdownlint',
}

-- 2. LSP
vim.pack.add { 'https://github.com/b0o/schemastore.nvim' }

vim.lsp.config('html', { filetypes = { 'html', 'htmldjango', 'handlebars' } })
vim.lsp.config('cssls', {
  settings = {
    css = { validate = true },
    scss = { validate = true },
    less = { validate = true },
  },
})

vim.lsp.config('emmet_ls', {
  filetypes = {
    'html',
    'css',
    'scss',
    'javascript',
    'typescript',
    'javascriptreact',
    'typescriptreact',
    'rust',
  },
})

vim.lsp.config('jsonls', {
  settings = {
    json = {
      schemas = require('schemastore').json.schemas(),
      validate = { enable = true },
    },
  },
})

vim.lsp.enable {
  'ts_ls',
  'html',
  'cssls',
  'emmet_ls',
  'oxlint',
  'jsonls',
}

vim.api.nvim_create_autocmd('LspAttach', {
  group = vim.api.nvim_create_augroup('custom-oxlint-keymaps', { clear = true }),
  callback = function(args)
    local client = vim.lsp.get_client_by_id(args.data.client_id)
    if not client or client.name ~= 'oxlint' then return end
    vim.keymap.set('n', '<leader>cx', '<cmd>LspOxlintFixAll<CR>', {
      buf = args.buf,
      desc = 'Oxlint: fix all',
    })
  end,
})
vim.api.nvim_create_autocmd('FileType', {
  group = vim.api.nvim_create_augroup('custom-stylelint-keymaps', { clear = true }),
  pattern = { 'css', 'scss' },
  callback = function(args)
    vim.keymap.set('n', '<leader>cs', function() require('conform').format { bufnr = args.buf, formatters = { 'stylelint' } } end, {
      buf = args.buf,
      desc = 'Oxlint: fix all',
    })
  end,
})
-- 3. Formatting
local conform = require 'conform'
for _, ft in ipairs {
  'javascript',
  'javascriptreact',
  'typescript',
  'typescriptreact',
  'html',
  'css',
  'scss',
  'json',
  'jsonc',
  'markdown',
} do
  conform.formatters_by_ft[ft] = { 'prettierd' }
end
-- 4. Linting
local lint = require 'lint'
lint.linters_by_ft.css = { 'stylelint' }
lint.linters_by_ft.scss = { 'stylelint' }

-- 5. Treesitter
require('nvim-treesitter').install {
  'javascript',
  'typescript',
  'tsx',
  'css',
  'scss',
  'json',
  'jsdoc',
  'graphql',
}
vim.treesitter.language.register('json', 'jsonc')
vim.filetype.add {
  extension = { 'json', 'jsonc' },
  filename = {
    ['tsconfig.json'] = 'jsonc',
    ['.eslintrc.json'] = 'jsonc',
    ['tsconfig.base.json'] = 'jsonc',
  },
}
-- 6. Editing Helpers
vim.pack.add {
  'https://github.com/windwp/nvim-ts-autotag',
  'https://github.com/NvChad/nvim-colorizer.lua',
  'https://github.com/vuki656/package-info.nvim',
}
require('nvim-ts-autotag').setup()
require('colorizer').setup {
  filetypes = {
    'css',
    'scss',
    'html',
    'javascript',
    'typescript',
  },
  user_default_options = {
    css = true,
    tailwind = true,
  },
}
require('package-info').setup()
