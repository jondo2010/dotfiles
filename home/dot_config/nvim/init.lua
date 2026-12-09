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

vim.keymap.set({ "n", "i" }, "<C-s>", "<Cmd>write<CR>", {
    desc = "Save the current buffer",
})
