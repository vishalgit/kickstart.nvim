-- ============================================================
-- toggleterm.nvim — multiple terminals + C-hjkl nav + M-hjkl resize
-- ============================================================
--
-- Keys (all modes noted work from inside a terminal too):
--   <C-\>          toggle terminal #N (default #1, e.g. 3<C-\> → #3)
--   <leader>wh     open a NEW horizontal terminal
--   <leader>wv     open a NEW vertical terminal
--   <leader>wf     open a NEW floating terminal
--   <leader>wt     pick a terminal from a list (:TermSelect)
--   <leader>wa     toggle all terminals
--   <C-h/j/k/l>    move focus between ANY windows (n, i, t, v)
--   <M-h/j/k/l>    resize the current window (n, i, t, v)
--   <Esc><Esc>     leave terminal mode (already in init.lua)

vim.pack.add { { src = 'https://github.com/akinsho/toggleterm.nvim' } }

require('toggleterm').setup {
  -- Different size depending on split direction
  size = function(term)
    if term.direction == 'horizontal' then
      return 15
    elseif term.direction == 'vertical' then
      return math.floor(vim.o.columns * 0.4)
    end
  end,
  open_mapping = [[<C-\>]],
  insert_mappings = true, -- <C-\> also works in insert mode
  terminal_mappings = true, -- ...and in terminal mode
  start_in_insert = true,
  persist_size = true,
  persist_mode = true, -- remember if you were in normal/terminal mode
  direction = 'horizontal', -- default for <C-\>
  close_on_exit = true,
  shade_terminals = true,
  float_opts = { border = 'curved' },
  winbar = {
    enabled = true, -- shows the terminal number so you know which is which
    name_formatter = function(term) return term.name end,
  },
}

-- ------------------------------------------------------------
-- Creating new terminals
-- Terminal:new() auto-assigns the next free id, so every press
-- gives you another terminal instead of re-toggling #1.
-- ------------------------------------------------------------
local Terminal = require('toggleterm.terminal').Terminal

local function new_term(direction)
  return function() Terminal:new({ direction = direction }):toggle() end
end

local map = vim.keymap.set
map('n', '<leader>wh', new_term 'horizontal', { desc = '[T]erminal new [h]orizontal' })
map('n', '<leader>wv', new_term 'vertical', { desc = '[T]erminal new [v]ertical' })
map('n', '<leader>wf', new_term 'float', { desc = '[T]erminal new [f]loat' })
-- which-key group label
pcall(function() require('which-key').add { { '<leader>w', group = 'Terminal [w]indows' } } end)

map('n', '<leader>wt', '<Cmd>TermSelect<CR>', { desc = '[T]erminal select' })
map('n', '<leader>wa', '<Cmd>ToggleTermToggleAll<CR>', { desc = '[T]erminal toggle [a]ll' })

-- ------------------------------------------------------------
-- Window navigation: <C-hjkl> everywhere
-- <Cmd>…<CR> runs without leaving the current mode first, so it
-- works straight from terminal mode (no <Esc><Esc> needed).
-- ------------------------------------------------------------
local modes = { 'n', 'i', 't', 'v' }

map(modes, '<C-h>', '<Cmd>wincmd h<CR>', { desc = 'Focus left window' })
map(modes, '<C-j>', '<Cmd>wincmd j<CR>', { desc = 'Focus lower window' })
map(modes, '<C-k>', '<Cmd>wincmd k<CR>', { desc = 'Focus upper window' })
map(modes, '<C-l>', '<Cmd>wincmd l<CR>', { desc = 'Focus right window' })

-- ------------------------------------------------------------
-- Window resizing: <M-hjkl> everywhere
--   h = narrower, l = wider, j = shorter, k = taller
-- ------------------------------------------------------------
local step = 3

map(modes, '<M-h>', '<Cmd>vertical resize -' .. step .. '<CR>', { desc = 'Shrink window width' })
map(modes, '<M-l>', '<Cmd>vertical resize +' .. step .. '<CR>', { desc = 'Grow window width' })
map(modes, '<M-j>', '<Cmd>resize -' .. step .. '<CR>', { desc = 'Shrink window height' })
map(modes, '<M-k>', '<Cmd>resize +' .. step .. '<CR>', { desc = 'Grow window height' })

-- vim: ts=2 sts=2 sw=2 et
