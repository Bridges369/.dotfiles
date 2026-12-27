vim.diagnostic.config({
  virtual_text = true,
  underline = true,
  severity_sort = true,
  float = { border = "rounded", source = "always" },
  signs = { text = {
    [vim.diagnostic.severity.ERROR] = "E",
    [vim.diagnostic.severity.WARN] = "W",
    [vim.diagnostic.severity.INFO] = "I",
    [vim.diagnostic.severity.HINT] = "H",
  } },
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("PontesLsp", { clear = true }),
  callback = function(ev)
    local function map(key, fn)
      vim.keymap.set("n", key, fn, { buffer = ev.buf, silent = true })
    end

    map("gd", vim.lsp.buf.definition)
    map("gD", vim.lsp.buf.declaration)
    map("gi", vim.lsp.buf.implementation)
    map("grr", vim.lsp.buf.references)
    map("gl", vim.diagnostic.open_float)
    map("<leader>rn", vim.lsp.buf.rename)
    map("<leader>ca", vim.lsp.buf.code_action)
    map("<leader>q", vim.diagnostic.setloclist)
    map("K", function()
      vim.lsp.buf.hover({ border = "rounded" })
    end)
    map("gs", function()
      vim.lsp.buf.signature_help({ border = "rounded" })
    end)
    map("[d", function()
      vim.diagnostic.jump({ count = -1, float = true })
    end)
    map("]d", function()
      vim.diagnostic.jump({ count = 1, float = true })
    end)
    vim.api.nvim_buf_create_user_command(ev.buf, "Format", function()
      vim.lsp.buf.format({ bufnr = ev.buf, async = true })
    end, { force = true })
  end,
})
