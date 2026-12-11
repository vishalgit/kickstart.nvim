require('custom.mason').ensure {
  'roslyn-language-server',
  'csharpier',
}
vim.pack.add { 'https://github.com/seblyng/roslyn.nvim' }
---@diagnostic disable-next-line: undefined-field
require('roslyn').setup {
  broad_search = true,
  lock_target = false,
}
vim.lsp.config('roslyn', {
  settings = {
    ['csharp|background_analysis'] = {
      dotnet_analyzer_diagnostics_scope = 'fullSolution',
      dotnet_compiler_diagnostics_scope = 'fullSolution',
    },
  },
})
local conform = require 'conform'
conform.formatters_by_ft.cs = { 'csharpier' }
conform.formatters.csharpier = {
  command = 'dotnet',
  args = { 'csharpier', '--write-stdout', '$FILENAME' },
  stdin = true,
}
