vim.opt.termguicolors = true
vim.g.nord_cursor_line_number_background = 1
vim.g.nord_uniform_status_lines = 1
vim.g.nord_italic = 1
vim.g.nord_italic_comments = 1
vim.g["airline#extensions#tabline#enabled"] = 1
vim.g["airline#extensions#tabline#formatter"] = "unique_tail_improved"
vim.g.airline_powerline_fonts = 1

vim.pack.add({
  { src = "https://github.com/nordtheme/vim", name = "nord-vim" },
  "https://github.com/vim-airline/vim-airline",
  "https://github.com/vim-airline/vim-airline-themes",
})

vim.cmd.colorscheme("nord")
vim.cmd("highlight Normal guibg=NONE ctermbg=NONE")
vim.cmd("highlight NonText guibg=NONE ctermbg=NONE")
