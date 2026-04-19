vim.o.guifont = "VictorMono Nerd Font:h18"
   -- Cambia automáticamente al directorio del archivo actual
vim.cmd("colorscheme kanagawa")
require('basicSetup')
require('buscar')
require('toggle')
require('fzfConf')
require("flashx")
require('autocomplete')
require('gitpro')
require('neotree')
require('git_net')
require('infobox')
require('lineFlash')
require('run_compiler')
require('selectRunTask')
  require('packer').startup(function(use)
    use 'wbthomason/packer.nvim'
use { "rebelot/kanagawa.nvim" }
    -- Ejemplo de plugin
    use 'nvim-lua/plenary.nvim'
    use({
    "folke/flash.nvim",
    config = function()
      require("flash").setup({
	mappings = false, -- Desactiva mapeos globales
      modes = {
        char = {
          enabled = false, -- Esto evita que 't', 'f', etc. activen flash
        },
      },
    })
  end,
})
use({
  "L3MON4D3/LuaSnip", -- motor de snippets moderno
  requires = { "rafamadriz/friendly-snippets" }, -- colección gigante de snippets
  config = function()
    -- Carga los snippets estilo VSCode (como los de HTML)
    require("luasnip.loaders.from_vscode").lazy_load()
  end,
})
  use 'saadparwaiz1/cmp_luasnip'
  use 'hrsh7th/nvim-cmp'
  use 'hrsh7th/cmp-buffer'
 -- Explorador de archivos
    use {
    "nvim-neo-tree/neo-tree.nvim",
    branch = "v3.x",
    requires = {
      "nvim-lua/plenary.nvim",
      "nvim-tree/nvim-web-devicons", -- opcional, para íconos bonitos
      "MunifTanjim/nui.nvim",
    }
  }
    -- FZF con Lua
  use {
    "ibhagwan/fzf-lua",
    requires = { "nvim-tree/nvim-web-devicons" }
  }
end)
