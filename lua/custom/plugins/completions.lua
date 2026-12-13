-- lua/custom/plugins/completions
-- Snippet + blink.cmp tweaks on top of kickstart's setup
-- [[ Snippets ]] --
vim.pack.add { 'https://github.com/rafamadriz/friendly-snippets' }
local vscode_loader = require 'luasnip.loaders.from_vscode'
vscode_loader.lazy_load { paths = { vim.fn.stdpath 'config' .. '/snippets' } }
vscode_loader.lazy_load()

-- blink.cmp config table is live after setup()
local blink_config = require 'blink.cmp.config'
---@diagnostic disable-next-line: undefined-field
blink_config.completion.trigger.prefetch_on_insert = false
