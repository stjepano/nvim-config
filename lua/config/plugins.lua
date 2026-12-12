-- Plugins are managed by Neovim's built-in vim.pack.
-- Update with :packupdate; the versions in use are pinned in
-- nvim-pack-lock.json, which belongs in git.

local gh = function(repo) return "https://github.com/" .. repo end

vim.pack.add({
  gh("miikanissi/modus-themes.nvim"),
  gh("ibhagwan/fzf-lua"),
  gh("nvim-mini/mini.pairs"),
  gh("zbirenbaum/copilot.lua"), -- set up on demand, see config.tools
}, { confirm = false })

require("modus-themes").setup({
  style = "modus_vivendi",
  variants = { modus_vivendi = "tinted" },
  dim_inactive = true, -- like Emacs dimmer: non-current windows are dimmed
})
vim.cmd.colorscheme("modus_vivendi")

require("fzf-lua").setup({})

require("mini.pairs").setup()
