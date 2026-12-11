-- lua/custom/mason.lua
-- Shared helper: isntall Mason packages from any custom plugin file.
-- require('custom.mason').ensure { 'prettierd', 'eslint_d' }

local registry = require 'mason-registry'
-- Extra registry source for roslyn
registry.sources:append 'github:Crashdummyy/mason-registry'

local M = {}

---@param names string[] Mason package names
---@param on_installed? fun(name: string) runs after each successful install
function M.ensure(names, on_installed)
  registry.refresh(function()
    for _, name in ipairs(names) do
      local ok, pkg = pcall(registry.get_package, name)
      if not ok then
        vim.notify('mason: no package named ' .. name, vim.log.levels.ERROR)
      elseif not pkg:is_installed() and not pkg:is_installing() then
        vim.notify('mason: installing ' .. name)
        pkg:install({}, function(success, err)
          vim.schedule(function()
            if success then
              if on_installed then on_installed(name) end
            else
              vim.notify('mason: failed to install ' .. name .. ': ' .. tostring(err), vim.log.levels.ERROR)
            end
          end)
        end)
      end
    end
  end)
end

return M
