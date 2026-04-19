
-- ======================================================
--  CMP (autocompletado)
-- ======================================================

local cmp = require("cmp")
local luasnip = require("luasnip")

cmp.setup({
  snippet = {
    expand = function(args)
      luasnip.lsp_expand(args.body)
    end,
  },

  mapping = cmp.mapping.preset.insert({
    ["<CR>"] = cmp.mapping.confirm({ select = true }),
    ["<C-Space>"] = cmp.mapping.complete()
  }),

  sources = {
    { name = "luasnip", max_item_count = 5},
    { name = "buffer",    max_item_count = 5 },
    { name = "path",      max_item_count = 5 },
  },
})

