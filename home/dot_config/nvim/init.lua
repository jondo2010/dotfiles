vim.g.mapleader = ","

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.mouse = "a"
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.splitright = true
vim.opt.splitbelow = true
vim.opt.expandtab = true
vim.opt.shiftwidth = 4
vim.opt.tabstop = 4
vim.opt.undofile = true
vim.opt.termguicolors = true

local save_options = { noremap = true, silent = true }
vim.api.nvim_set_keymap("n", "<C-s>", "<Cmd>write<CR>", save_options)
vim.api.nvim_set_keymap("i", "<C-s>", "<Cmd>write<CR>", save_options)
