# Neovim configuration: notes for AI assistants

Neovim 0.13 setup for C development, run in a terminal, built as the
counterpart of `~/.emacs.d` (see its AGENTS.md or CLAUDE.md). The user is
coming back to Vim from Emacs: when explaining keys, give the Emacs
equivalent too.

## Layout

`init.lua` sets `<leader>` (Space) and loads `lua/config/`: `options`,
`plugins`, `lsp`, `keymaps`. `tools.lua` (terminal, hover split, Copilot
toggle) and `signature.lua` are required from `keymaps.lua`.

## Check the installed docs, not memory

Neovim's LSP, completion and `vim.pack` APIs changed a lot in 0.11–0.13.
Before using an API or option, read it in `/usr/share/nvim/runtime/doc`
(`lsp.txt`, `pack.txt`, `options.txt`, `insert.txt`). Read a plugin's own
source under `~/.local/share/nvim/site/pack/core/opt/` before configuring it.

## Plugins

Managed by the built-in `vim.pack`. `nvim-pack-lock.json` pins versions and
is committed; don't edit it by hand. Plugins: modus-themes.nvim, fzf-lua,
mini.pairs, copilot.lua, nvim-treesitter-textobjects. The main
nvim-treesitter plugin is deliberately NOT used: the C parser ships with
Neovim and the textobjects plugin carries its own queries, so
nvim-treesitter would only add a tree-sitter-CLI dependency.

## Testing

- Most things: `nvim --headless -c 'luafile test.lua' -c 'qa!'`.
- Anything triggered by typing (completion, TextChangedI, InsertCharPre)
  does not fire with `nvim_feedkeys` in headless mode. Instead start
  `nvim --headless --listen SOCK file`, send keys with
  `nvim --server SOCK --remote-send '...'` and read state with
  `--remote-expr` (e.g. `pumvisible()`, `complete_info()`, `getline()`).
- Formatting: put test files under `~`, not `/tmp`, so clangd finds
  `~/.clang-format`.
- Use the scratchpad for test projects, never this repository.

## Things that are deliberate

- C indentation (`cinoptions = ":0,l1,(0,Ws,g0,N-s"`) was verified to match
  clang-format output line for line. `L` is left at its default so labels
  stay flush left. Re-run the clang-format-then-`gg=G` diff after changes.
- Completion does not use the built-in `'autocomplete'` option: it opened
  on new lines and has no minimum word length. `lsp.lua` has its own
  trigger (2+ word characters or `.`/`->`, 200 ms debounce, no reopen after
  accepting). `completeopt` preselects without inserting; `<CR>` accepts
  with `<C-y>` when an item is selected, else falls back to
  `MiniPairs.cr()`. clangd runs with `--limit-results=15`
  and `--header-insertion=never` (completion never adds `#include`).
- Copilot is off by default. `copilot.lua` is set up on the first
  `<leader>ac`; `should_attach` checks `vim.b.copilot_enabled`, so it is
  per buffer, like Emacs's `copilot-mode`.
- Never map `<leader>` keys in terminal mode: every Space typed in the
  shell would wait for the mapping timeout.
- `signature.lua` is a port of `my-insert-function-signature` in
  `~/.emacs.d/init.el`; change both together.
- C style must also agree with `~/.clang-format` and Emacs; see the Emacs
  notes.

## Docs and git

- When adding or changing a key, update `README.md`: its key tables and the
  Emacs-to-Neovim cheat sheet.
- Git repo with `origin` at github.com/stjepano/nvim-config. Commit only
  when asked.
