-- lua/custom/plugins/options.lua
-- Personal options and keymamps
--  [[ Options ]]
vim.o.relativenumber = true
vim.o.undofile = false

-- Global statusline so horizontal splits draw a `horiz` seperator line
vim.o.laststatus = 3
vim.opt.fillchars = { vert = '│', horiz = '─', verthoriz = '┼' }

-- Default indent width
vim.opt.tabstop = 2
vim.o.shiftwidth = 2
vim.o.softtabstop = 2
vim.o.expandtab = true

-- [[ Windows keymaps ]]
vim.keymap.set('n', '|', '<cmd>vsplit<CR>', { desc = 'Vertical split' })
vim.keymap.set('n', '_', '<cmd>split<CR>', { desc = 'Horizontal split' })
vim.keymap.set('n', '<M-H>', '3<C-w><', { desc = 'Shrink window width' })
vim.keymap.set('n', '<M-L>', '3<C-w>>', { desc = 'Grow window width' })
vim.keymap.set('n', '<M-J>', '3<C-w>-', { desc = 'Shrink window height' })
vim.keymap.set('n', '<M-K>', '3<C-w>+', { desc = 'Grow window height' })

-- [[ Visible split lines ]] re-applied after every :colorscheme
local function win_seperator() vim.api.nvim_set_hl(0, 'WinSeperator', { fg = '#7aa2f7', bg = 'NONE' }) end
win_seperator()
vim.api.nvim_create_autocmd('ColorScheme', {
  group = vim.api.nvim_create_augroup('custom-win-seperator', { clear = true }),
  callback = win_seperator,
})

-- [[ Telecope overrides ]] same lhs = replaces kickstart's mapping
local builtin = require 'telescope.builtin'
vim.keymap.set(
  'n',
  '<leader>sf',
  function()
    builtin.find_files {
      find_command = { 'rg', '--files', '--hidden', '--glob', '!.git/*', '--glob', '!**/node_modules/**' },
    }
  end,
  { desc = '[S]earch [F]iles' }
)
vim.keymap.set(
  'n',
  '<leader>sn',
  function()
    builtin.find_files {
      cwd = vim.fn.stdpath 'config',
      follow = true,
      hidden = true,
    }
  end,
  { desc = '[S]earch [N]eovim files' }
)
