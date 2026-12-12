local opt = vim.opt

-- Look
opt.termguicolors = true
opt.number = true
opt.cursorline = false
opt.signcolumn = "yes"
opt.scrolloff = 5

-- Indentation: 4 spaces, never tabs
opt.expandtab = true
opt.tabstop = 4
opt.shiftwidth = 4
opt.softtabstop = 4

-- Behaviour
opt.mouse = "a"
opt.clipboard = "unnamedplus" -- share yanks with the system clipboard, like Emacs
opt.undofile = true           -- undo history survives restarts
opt.ignorecase = true
opt.smartcase = true
opt.splitright = true
opt.splitbelow = true
opt.updatetime = 300

-- Completion menu: first item preselected but not inserted, so Enter
-- accepts it (like Corfu). The popup is opened by the trigger in lsp.lua.
opt.completeopt = { "menuone", "noinsert", "popup" }
opt.pumheight = 10 -- menu shows at most 10 rows; the rest scrolls

local group = vim.api.nvim_create_augroup("config_options", { clear = true })

-- C/C++: BSD/Allman indentation matching ~/.clang-format and Emacs:
-- braces on their own line, `case` in line with `switch`, continued
-- arguments aligned under the opening parenthesis, labels flush left.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "c", "cpp" },
  callback = function()
    vim.bo.cindent = true
    vim.bo.cinoptions = ":0,l1,(0,Ws,g0,N-s"
  end,
})

-- Tree-sitter highlighting for C (the parser ships with Neovim)
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "c",
  callback = function(args)
    pcall(vim.treesitter.start, args.buf)
  end,
})

-- Markdown: wrap long lines on screen without inserting line breaks
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = "markdown",
  callback = function()
    vim.opt_local.wrap = true
    vim.opt_local.linebreak = true
  end,
})
