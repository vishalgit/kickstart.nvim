require 'kickstart.plugins.debug'
require('custom.mason').ensure { 'netcoredbg', 'codelldb' }
require('dap-cs').setup {}
