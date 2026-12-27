vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

vim.pack.add({
  "https://github.com/nvim-lua/plenary.nvim",
  "https://github.com/nvim-tree/nvim-web-devicons",
  "https://github.com/nvim-tree/nvim-tree.lua",
  "https://github.com/nvim-telescope/telescope.nvim",
})

require("nvim-tree").setup({
  view = { width = 30, side = "left" },
  renderer = { group_empty = true },
  diagnostics = { enable = true },
  update_focused_file = { enable = true, update_root = false },
  on_attach = function(buf)
    local api = require("nvim-tree.api")
    api.map.on_attach.default(buf)
    local opt = { buffer = buf, silent = true, nowait = true }
    vim.keymap.set("n", "l", api.node.open.edit, opt)
    vim.keymap.set("n", "h", api.node.navigate.parent_close, opt)
    vim.keymap.set("n", "v", api.node.open.vertical, opt)
  end,
})

local actions = require("telescope.actions")
require("telescope").setup({
  defaults = {
    file_ignore_patterns = { "^build[/\\]", "^build%.clang[/\\]", "^%.git[/\\]" },
    mappings = { i = {
      ["<C-j>"] = actions.move_selection_next,
      ["<C-k>"] = actions.move_selection_previous,
    } },
  },
})

local pick = require("telescope.builtin")
local map = vim.keymap.set
map("n", "<leader>ff", pick.find_files, { desc = "Arquivos" })
map("n", "<leader>fg", pick.live_grep, { desc = "Buscar texto" })
map("n", "<leader>fb", pick.buffers, { desc = "Buffers" })
map("n", "<leader>fh", pick.help_tags, { desc = "Ajuda" })
