vim.lsp.enable('lua_ls', false)
local registry = require 'mason-registry'
registry.refresh(function()
  local ok, pkg = pcall(registry.get_package, 'emmylua_ls')
  if not ok then
    vim.notify('mason: no emmylua_ls package in the registry', vim.log.levels.ERROR)
    return
  end
  if pkg:is_installed() or pkg:is_installing() then return end
  vim.notify 'mason: installing emmylua_ls'
  pkg:install({}, 
    ---@param success boolean
    ---@param err any
    function(success, err)
    vim.schedule(function()
      if success then
        vim.notify 'mason: installed emmylua_ls'
        vim.lsp.enable 'emmylua_ls'
      else
        vim.notify('mason: failed to install emmylua_ls: ' .. tostring(err), vim.log.levels.ERROR)
      end
    end)
  end)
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
vim.lsp.enable 'emmylua_ls'
