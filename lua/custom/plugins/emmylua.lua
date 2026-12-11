vim.lsp.enable('lua_ls', false)
require('custom.mason').ensure({'emmylua_ls'}, function()
  vim.lsp.enable 'emmylua_ls'
end)
vim.lsp.config('emmylua_ls', {
  cmd = { vim.fn.stdpath 'data' .. '/mason/bin/emmylua_ls'},
 capabilities = require('blink.cmp').get_lsp_capabilities(),
 on_init = function(client)
      client.server_capabilities.documentFormattingProvider = false
      if client.workspace_folders then
        local path = client.workspace_folders[1].name
        if
          path ~= vim.fn.stdpath 'config' and (vim.uv.fs_stat(path .. '/.emmyrc.json') or vim.uv.fs_stat(path .. '/.luarc.json')) then
          return
          end
      end
      client.config.settings.emmylua = vim.tbl_deep_extend('force', client.config.settings.emmylua or {}, {
        runtime = { version = 'LuaJIT'},
        diagnostics = { globals = {'vim'}},
        workspace = {
          library = vim.api.nvim_get_runtime_file('', true),
        },
      })
 end,
})
