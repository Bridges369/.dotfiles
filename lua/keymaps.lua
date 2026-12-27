local opts = { noremap = true, silent = true }
local term_opts = { silent = true }

-- Shorten function name
local keymap = vim.api.nvim_set_keymap

--Remap space as leader key
keymap("", "<Space>", "<Nop>", opts)
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Modes
--   normal_mode = "n",
--   insert_mode = "i",
--   visual_mode = "v",
--   visual_block_mode = "x",
--   term_mode = "t",
--   command_mode = "c",


-- NORMAL --
-- Window navigation
keymap("n", "<S-q>", ":q!<CR>", opts)
keymap("n", "<S-w>", ":wq<CR>", opts)
keymap("n", "<C-h>", "<C-w>h", opts)
keymap("n", "<C-j>", "<C-w>j", opts)
keymap("n", "<C-k>", "<C-w>k", opts)
keymap("n", "<C-l>", "<C-w>l", opts)

-- Buffer navigation
keymap("n", "ba", ":badd new buffer", opts)
keymap("n", "bd", ":buffer # | bdelete #<CR>", opts)
keymap("n", "bl", ":buffer #<CR>", opts)
keymap("n", "bn", ":bnext<CR>", opts)
keymap("n", "bp", ":bprevious<CR>", opts)

-- Tab navigation
keymap("n", "ta", "<cmd>tabnew<CR>", opts) -- cria uma nova guia
keymap("n", "td", "<cmd>tabclose<CR>", opts) -- fecha a guia atual
keymap("n", "tn", ":tabnext<CR>", opts) -- pula para a guia da direita
keymap("n", "tp", ":tabprevious<CR>", opts)  -- pula para a guia da esquerda

-- keymap("n", "tl", ":tab")

-- Resize window
keymap("n", "<C-Up>", ":resize +1<CR>", opts)
keymap("n", "<C-Down>", ":resize -1<CR>", opts)
keymap("n", "<C-Right>", ":vertical resize -1<CR>", opts)
keymap("n", "<C-Left>", ":vertical resize +1<CR>", opts)

-- Add new lines
keymap("n", "op", "o<Esc>k", opts)
keymap("n", "oi", "O<Esc>j", opts)
keymap("n", "oo", "A<CR>", opts)

-- Move lines
keymap("n", "<A-j>", ":m .+1<CR>==", opts)
keymap("n", "<A-k>", ":m .-2<CR>==", opts)
keymap("n", "<S-Tab>", "<<", opts)
keymap("n", "<Tab>", ">>", opts)

-- NvimTree
keymap("n", "<Leader>fe", "<cmd>NvimTreeToggle<CR>", opts)

-- Get a new GUID
keymap("n", "<Leader>g",
  ":!pwsh -NoProfile -NoLogo -Command \"'(New-Guid).ToString() | Clip '\"<CR><CR>", opts)

-- INSERT -- 
-- Move lines
keymap("i", "<A-j>", "<Esc>:m .+1<CR>==gi", opts)
keymap("i", "<A-k>", "<Esc>:m .-2<CR>==gi", opts)

-- Esc
keymap("i", "kl", "<Esc>", opts)
keymap("i", "lk", "<Esc>", opts)

-- VISUAL --
-- Fix paste
keymap("v", "p", '"_dp', opts)

-- Move lines
keymap("v", "<A-j>", ":m .+1<CR>==", opts)
keymap("v", "<A-k>", ":m .-2<CR>==", opts)
keymap("v", "<Tab>", ">gv", opts)
keymap("v", "<S-Tab>", "<gv", opts)



-- VISUAL BLOCK --
-- Move lines
keymap("x", "<A-j>", ":move '>+1<CR>gv-gv", opts)
keymap("x", "<A-k>", ":move '<-2<CR>gv-gv", opts)


-- TERMINAL --
keymap("t", "<ESC>", "<C-\\><C-n>", opts) -- exit terminal
keymap("n", "<Leader>e", ":split term://pwsh<CR>:res 10<CR>", opts)
