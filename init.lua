local dot = vim.fs.joinpath(vim.env.USERPROFILE, ".dotfiles")
vim.opt.runtimepath:prepend(dot)
vim.o.packlockfile = vim.fs.joinpath(dot, "nvim-pack-lock.json")

require("options")
require("pontes.base")
require("pontes.visual")
require("pontes.navegacao")
require("pontes.edicao")

