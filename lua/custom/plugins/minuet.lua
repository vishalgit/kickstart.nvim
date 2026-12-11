vim.pack.add {"https://github.com/milanglacier/minuet-ai.nvim"}

require('minuet').setup {
  provider = 'openai_fim_compatible',
  provider_options = {
    openai_fim_compatible = {
      api_key = 'DEEPSEEK_API_KEY',
      name = 'deepseek',
      optional = {
        max_tokens = 256,
        top_p = 0.9,
      },
    },
  },
}

-- blink.cmp source , on in evry buffer
require('blink.cmp').add_source_provider('minuet', { name = 'minuet', module = 'minuet.blink', score_offset = 8 })
---@diagnostic disable-next-line: undefined-field
table.insert(require('blink.cmp.config').sources.default, 'minuet')
-- vim: ts=2 sts=2 sw=2 et
