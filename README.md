# Neovim configuration

A compact Neovim setup for **C development**, the counterpart of my Emacs
configuration. Built for Neovim 0.13 in a terminal, using built-in features
wherever they exist: the LSP client, completion, Tree-sitter and the
`vim.pack` plugin manager.

- **Code:** clangd for completion, navigation, diagnostics and formatting on save.
- **Find:** fzf-lua for files, buffers, project search and symbols.
- **Extras:** a toggleable terminal, optional Copilot, and a command that
  writes out a function's full signature for you to fill in.

## Setup

Install the external tools:

| Tool | Used for |
| --- | --- |
| `clangd` | C/C++ language server |
| `fzf`, `rg`, `fd`, `bat` | fzf-lua's picker, project search, file listing and previews |
| `wl-copy` (Wayland) | Sharing yanks with the system clipboard |

Copilot needs nothing extra: it downloads its own server the first time it
starts.

Clone this repository to `~/.config/nvim` and start `nvim`. The plugins
install on first start, at the versions pinned in `nvim-pack-lock.json`.

clangd needs `compile_commands.json` for your project's include paths and
flags; for CMake, configure with `-DCMAKE_EXPORT_COMPILE_COMMANDS=ON`.
Formatting follows the nearest `.clang-format` (for example `~/.clang-format`).

## Keys

`<leader>` is **Space**. Run `:map <leader>` to list leader keys.

### Find (fzf-lua)

| Keys | Action |
| --- | --- |
| `Space f f` | Find a file |
| `Space f g` | Search project text (ripgrep) |
| `Space f w` | Search project for the word under the cursor |
| `Space f b` | Switch buffer |
| `Space f l` | Search lines in the buffer |
| `Space f s` / `Space f S` | Jump to a symbol in the buffer / project |
| `Space f d` | Diagnostics in the buffer |
| `Space f o` | Recent files |
| `Space f r` | Resume the last search |
| `Space f h` | Search Neovim help |

In a picker, type to filter, move with `Ctrl-n`/`Ctrl-p` or the arrows, and
press `Enter` to open. `Esc` closes it.

### Windows

`Space w` followed by a key does what `Ctrl-w` followed by that key does,
except `o`, which goes to the other window as in Emacs.

| Keys | Action |
| --- | --- |
| `Space w o` | Go to the other (next) window |
| `Space w s` / `Space w v` | Split below / split right |
| `Space w h` / `j` / `k` / `l` | Go to the window left / below / above / right |
| `Space w H` / `J` / `K` / `L` | Move the window to the far left / bottom / top / far right |
| `Space w =` | Make all windows the same size |
| `Space w c` | Close the window |
| `Space w O` | Close all other windows |

### Code (clangd)

| Keys | Action |
| --- | --- |
| `gd` / `gD` | Go to definition / declaration |
| `Ctrl-o` / `Ctrl-i` | Jump back / forward |
| `K` | Hover documentation (press again to enter the window) |
| `Space c k` | Documentation in a split that stays open (`q` closes it) |
| `Ctrl-s` (insert mode) | Signature help while typing arguments |
| `grr` | Find references (fzf picker, like `Space f s`) |
| `grn` | Rename symbol everywhere |
| `gra` | Code actions |
| `gO` | Symbols in the buffer |
| `[d` / `]d` | Previous / next diagnostic |
| `Space c d` | Show the diagnostics for this line |
| `Space c f` | Format the buffer (also happens on save) |
| `Space c s` | Replace the function name under the cursor with its signature |
| `Space c o` | Open the header/implementation file (reuses the other window, or splits vertically) |

**Space c s** turns `add` into

```c
int add(int a,
        int b)
```

with the cursor on the first parameter, ready to be overwritten. A name
that isn't a function shows `No function signature found for NAME`.

### Completion

Like Corfu: the menu opens after a 0.2-second pause once you have typed 2
characters of a word, or right after `.` / `->`. A new line never opens it.
It shows up to 15 suggestions from clangd, 10 rows at a time. Accepting
one never adds an `#include`; add those yourself (or with `gra` when clangd
offers it as a fix).

| Keys | Action |
| --- | --- |
| `Enter` | Accept the selected item (the first is preselected) |
| `Ctrl-n` / `Ctrl-p` | Select the next / previous item |
| `Ctrl-e` | Close the menu without accepting |
| `Ctrl-x Ctrl-o` | Open the menu now |

When the menu is closed, `Enter` is an ordinary new line. Accepting a
function inserts its parameters as placeholders: type to replace the
selected one.

### Editing

| Keys | Action |
| --- | --- |
| `jj` (insert mode) | Leave insert mode, like `Esc` |
| `]f` / `[f` | Jump to the next / previous function (Tree-sitter) |
| `Alt-j` / `Alt-k` (or `Alt-↓` / `Alt-↑`) | Move the line or selection down / up |
| `Space t t` | Open or hide the terminal |
| `Esc Esc` (in the terminal) | Leave terminal input, so normal keys work |
| `Space a c` | Turn Copilot on or off in this buffer |

The terminal opens beside the current window, like `C-x 3`: in the
window to the right (or left) if there is one, otherwise in a new split
to the right, and takes the focus. `Space t t` from the terminal (after
`Esc Esc`) hides it again: the window gets back the file it showed, or
the split closes, and the focus returns to where you were. If the
terminal is open but you are in another window, `Space t t` jumps to it.

### Copilot

Copilot is **off by default**. `Space a c` starts it and enables it for the
current buffer; press it again to turn it off there. On first use it
downloads its server; sign in with `:Copilot auth signin` if asked.

| Keys (insert mode) | Action |
| --- | --- |
| `Alt-Enter` | Accept the suggestion |
| `Alt-w` / `Alt-l` | Accept one word / one line |
| `Alt-]` / `Alt-[` | Next / previous suggestion |
| `Ctrl-]` | Dismiss |

## Emacs to Neovim cheat sheet

| Emacs | Neovim | Action |
| --- | --- | --- |
| `C-x C-f` | `:e file` or `Space f f` | Open a file |
| `C-x C-s` | `:w` | Save |
| `C-x b` | `Space f b` | Switch buffer |
| `C-c s` | `Space f g` | Search project text |
| `C-c l` | `Space f l` | Search lines in the buffer |
| `C-c i` | `Space f s` | Jump to a symbol |
| `M-.` / `M-,` | `gd` / `Ctrl-o` | Definition / back |
| `M-?` | `grr` | References |
| `C-h .` | `K` | Documentation at point |
| `C-h f` / `C-h v` | `Space f h` or `:help topic` | Look up help |
| `C-c f` | `Space c s` | Insert function signature |
| `C-x C-v` | `Space c o` | Open the other (header/implementation) file |
| `C-c t` | `Space t t` | Terminal |
| `C-x o` | `Space w o` | Other window |
| `C-x 2` / `C-x 3` | `Space w s` / `Space w v` | Split below / right |
| `C-x 0` / `C-x 1` | `Space w c` / `Space w O` | Close window / close the others |
| `S-<arrow>` (windmove) | `Space w h/j/k/l` | Go to the window in a direction |
| `M-x copilot-mode` | `Space a c` | Toggle Copilot |
| `M-<up>` / `M-<down>` | `Alt-k` / `Alt-j` | Move line |
| `C-M-e` / `C-M-a` | `]f` / `[f` | Next / previous function |
| `C-S-<return>` | `O` | Open a line above |
| `C-S-<backspace>` | `dd` | Delete the line |
| `M-g g` | `42G` or `:42` | Go to line 42 |
| `M-%` in a region | `:'<,'>s/old/new/gc` | Replace in the selection |
| `C-/` | `u` | Undo |

## Files

| File | Contents |
| --- | --- |
| `init.lua` | Leader key and module loading |
| `lua/config/options.lua` | Editor options, C indentation, Tree-sitter |
| `lua/config/plugins.lua` | Plugin list and setup |
| `lua/config/lsp.lua` | clangd, completion, format on save |
| `lua/config/keymaps.lua` | Key bindings |
| `lua/config/tools.lua` | Terminal, hover split and Copilot toggle |
| `lua/config/signature.lua` | The insert-signature command |
| `nvim-pack-lock.json` | Pinned plugin versions (managed by `vim.pack`) |

Update plugins with `:packupdate`, review the changes, and `:write` to
apply them.
