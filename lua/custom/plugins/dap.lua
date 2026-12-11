require 'kickstart.plugins.debug'
require('custom.mason').ensure { 'netcoredbg', 'codelldb' }
vim.pack.add { 'https://github.com/nicholasmata/nvim-dap-cs' }
require('dap-cs').setup {}
