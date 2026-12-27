require("mason").setup({
  ui = { border = "rounded" },
  max_concurrent_installers = 4,
})

require("mason-lspconfig").setup({
  ensure_installed = {},
  automatic_enable = {
    "lua_ls", "pyright", "jsonls", "solargraph", "rust_analyzer",
  },
})
