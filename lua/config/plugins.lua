-- Plugins are managed by Neovim's built-in vim.pack.
-- Update with :packupdate; the versions in use are pinned in
-- nvim-pack-lock.json, which belongs in git.

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh("miikanissi/modus-themes.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("nvim-mini/mini.pairs"),
  gh("zbirenbaum/copilot.lua"), -- set up on demand, see config.tools
  -- Textobjects (]f/[f etc.): queries only, the C parser ships with Neovim,
  -- so the main nvim-treesitter plugin is not needed
  gh("nvim-treesitter/nvim-treesitter-textobjects"),
}, { confirm = false })

require("modus-themes").setup({
  style = "modus_vivendi",
  variants = { modus_vivendi = "tinted" },
  dim_inactive = true, -- like Emacs dimmer: non-current windows are dimmed
})
vim.cmd.colorscheme("modus_vivendi")

require("fzf-lua").setup({})

require("mini.pairs").setup()

require("nvim-treesitter-textobjects").setup({
  move = { set_jumps = true }, -- function jumps go into the jumplist (Ctrl-o returns)
})
