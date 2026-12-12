-- Neovim setup for C development.
-- A counterpart to ~/.emacs.d: clangd, format on save, fzf-lua search,
-- optional Copilot, a toggleable terminal. See README.md for the keys.

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("config.options")
require("config.plugins")
require("config.lsp")
require("config.keymaps")
