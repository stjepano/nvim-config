-- Key bindings. <leader> is Space. Run :map <leader> to list them, or
-- see README.md for the Emacs-to-Neovim cheat sheet.
local map = vim.keymap.set
local tools = require("config.tools")
local fzf = require("fzf-lua")

-- Find (fzf-lua; the Vertico + Consult equivalent)
map("n", "<leader>ff", fzf.files, { desc = "Find file" })
map("n", "<leader>fg", fzf.live_grep, { desc = "Search project text (ripgrep)" })
map("n", "<leader>fw", fzf.grep_cword, { desc = "Search project for word under cursor" })
map("n", "<leader>fb", fzf.buffers, { desc = "Switch buffer" })
map("n", "<leader>fl", fzf.blines, { desc = "Search lines in buffer" })
map("n", "<leader>fs", fzf.lsp_document_symbols, { desc = "Jump to symbol in buffer" })
map("n", "<leader>fS", fzf.lsp_live_workspace_symbols, { desc = "Jump to symbol in project" })
map("n", "<leader>fd", fzf.diagnostics_document, { desc = "Diagnostics in buffer" })
map("n", "<leader>fo", fzf.oldfiles, { desc = "Recent files" })
map("n", "<leader>fr", fzf.resume, { desc = "Resume last search" })
map("n", "<leader>fh", fzf.helptags, { desc = "Search Neovim help" })

-- Code (LSP). Built-in defaults also apply: K hover, grn rename,
-- grr references, gra code action, gri implementation, gO symbols,
-- Ctrl-S signature help in insert mode, [d ]d diagnostics.
map("n", "gd", vim.lsp.buf.definition, { desc = "Go to definition" })
map("n", "gD", vim.lsp.buf.declaration, { desc = "Go to declaration" })
map("n", "<leader>cf", function() vim.lsp.buf.format({ timeout_ms = 2000 }) end,
  { desc = "Format buffer" })
map("n", "<leader>cs", function() require("config.signature").insert() end,
  { desc = "Insert function signature" })
map("n", "<leader>ck", tools.hover_to_split, { desc = "Documentation in a split" })
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Show line diagnostics" })

-- Enter accepts the selected completion; otherwise it is a normal Enter
-- (through mini.pairs, which splits `{}` onto separate lines)
map("i", "<CR>", function()
  if vim.fn.pumvisible() == 1 and vim.fn.complete_info({ "selected" }).selected ~= -1 then
    return vim.keycode("<C-y>")
  end
  return require("mini.pairs").cr()
end, { expr = true, replace_keycodes = false, desc = "Accept completion or newline" })

-- jj in insert mode leaves to normal mode, like Esc
map("i", "jj", "<Esc>", { desc = "Leave insert mode" })

-- Move the line or selection up/down (Emacs move-text)
map("n", "<A-j>", "<cmd>move .+1<cr>==", { desc = "Move line down" })
map("n", "<A-k>", "<cmd>move .-2<cr>==", { desc = "Move line up" })
map("n", "<A-Down>", "<cmd>move .+1<cr>==", { desc = "Move line down" })
map("n", "<A-Up>", "<cmd>move .-2<cr>==", { desc = "Move line up" })
map("x", "<A-j>", ":move '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("x", "<A-k>", ":move '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })
map("x", "<A-Down>", ":move '>+1<cr>gv=gv", { desc = "Move selection down", silent = true })
map("x", "<A-Up>", ":move '<-2<cr>gv=gv", { desc = "Move selection up", silent = true })

-- Terminal (Eat on C-c t). Esc Esc leaves terminal input mode; from
-- there Space t t hides the terminal again.
map("n", "<leader>tt", tools.toggle_terminal, { desc = "Toggle terminal" })
map("t", "<Esc><Esc>", [[<C-\><C-n>]], { desc = "Terminal: normal mode" })

-- Copilot: off by default, toggled per buffer
map("n", "<leader>ac", tools.toggle_copilot, { desc = "Toggle Copilot in buffer" })

-- Clear search highlight
map("n", "<Esc>", "<cmd>nohlsearch<cr>", { desc = "Clear search highlight" })
