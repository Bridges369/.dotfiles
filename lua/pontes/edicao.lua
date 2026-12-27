vim.pack.add({
  "https://github.com/windwp/nvim-autopairs",
  "https://github.com/lewis6991/gitsigns.nvim",
  "https://github.com/tpope/vim-fugitive",
})

require("nvim-autopairs").setup({ check_ts = false })
local pares = require("nvim-autopairs.completion.cmp")
require("cmp").event:on("confirm_done", pares.on_confirm_done())

local gs = require("gitsigns")
gs.setup({
  on_attach = function(buf)
    local function map(key, fn)
      vim.keymap.set("n", key, fn, { buffer = buf, silent = true })
    end
    map("]c", function()
      if vim.wo.diff then vim.cmd("normal! ]c") else gs.nav_hunk("next") end
    end)
    map("[c", function()
      if vim.wo.diff then vim.cmd("normal! [c") else gs.nav_hunk("prev") end
    end)
    map("<leader>hp", gs.preview_hunk)
    map("<leader>hd", gs.diffthis)
    map("<leader>hb", function() gs.blame_line({ full = true }) end)
    map("<leader>hs", gs.stage_hunk)
    map("<leader>tb", gs.toggle_current_line_blame)
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("PontesSyntax", { clear = true }),
  pattern = { "c", "lua" },
  callback = function(ev)
    vim.treesitter.start(ev.buf)
  end,
})
