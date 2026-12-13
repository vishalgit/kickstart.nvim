-- lua/custom/plugins/git.lua
-- gitsigns = gutter signs only; Neogit = everything else

vim.pack.add {
  'https://github.com/nvim-lua/plenary.nvim',
  'https://github.com/sindrets/diffview.nvim',
  'https://github.com/NeogitOrg/neogit',
}

-- [[ Gitsigns override]]
require('gitsigns').setup {
  signs = {
    add = { text = '+' }, ---@diagnostic disable-line: missing-fields
    change = { text = '~' }, ---@diagnostic disable-line: missing-fields
    delete = { text = '_' }, ---@diagnostic disable-line: missing-fields
    topdelete = { text = '‾' }, ---@diagnostic disable-line: missing-fields
    changedelete = { text = '~' }, ---@diagnostic disable-line: missing-fields
  },
  current_line_blame = false,
  on_attach = function() end,
}

-- [[ Setup Neogit]]
local neogit = require 'neogit'
neogit.setup {
  kind = 'tab',
  integrations = {
    diffview = true,
    telescope = true,
  },
}

vim.keymap.set('n', '<leader>gg', function() neogit.open() end, { desc = 'Neogit status' })
vim.keymap.set('n', '<leader>gc', function() neogit.open { 'commit' } end, { desc = 'Neogit commit' })
vim.keymap.set('n', '<leader>gl', function() neogit.open { 'log' } end, { desc = 'Neogit log' })

pcall(function()
  require('which-key').add {
    { '<leader>g', group = '[G]it' },
    { '<leader>h', hidden = true, mode = { 'n', 'v' } },
  }
end)
