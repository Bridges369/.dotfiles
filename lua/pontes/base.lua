vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Ferramentas externas do windows


local tools = {
	[[C:\Program Files\7-Zip]],
	[[C:\Program Files\nodejs]],
}

vim.env.PATH = table.concat(tools, ";")
	.. ";"
	.. vim.env.PATH


vim.pack.add({
  "https://github.com/neovim/nvim-lspconfig",
  "https://github.com/mason-org/mason.nvim",
  "https://github.com/mason-org/mason-lspconfig.nvim",
})





require("keymaps")

vim.pack.add({
  "https://github.com/hrsh7th/nvim-cmp",
  "https://github.com/hrsh7th/cmp-nvim-lsp",
  "https://github.com/hrsh7th/cmp-buffer",
  "https://github.com/hrsh7th/cmp-path",
  "https://github.com/L3MON4D3/LuaSnip",
  "https://github.com/saadparwaiz1/cmp_luasnip",
  "https://github.com/rafamadriz/friendly-snippets",
})

require("plugins.cmp")
vim.lsp.config("*", {
  capabilities = require("cmp_nvim_lsp").default_capabilities(),
})


require("lsp.handlers")
require("lsp")
require("lsp.mason")
