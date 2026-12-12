-- Small commands used by the key bindings in keymaps.lua.
local M = {}

-- Terminal ---------------------------------------------------------------
-- One terminal at the bottom, toggled open and closed (like Eat on C-c t).

local term_buf

function M.toggle_terminal()
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    local win = vim.fn.bufwinid(term_buf)
    if win ~= -1 then
      if #vim.api.nvim_tabpage_list_wins(0) > 1 then
        vim.api.nvim_win_hide(win)
      end
      return
    end
    vim.cmd("botright split")
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd("botright split")
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
  vim.api.nvim_win_set_height(0, 15)
  vim.cmd.startinsert()
end

-- Hover in a split -------------------------------------------------------
-- Like a cloned *eldoc* buffer: the documentation for the symbol under
-- the cursor in a normal window that stays put while you keep editing.

function M.hover_to_split()
  local buf = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/hover" })[1]
  if not client then
    vim.notify("No language server with hover in this buffer", vim.log.levels.WARN)
    return
  end
  local word = vim.fn.expand("<cword>")
  local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
  client:request("textDocument/hover", params, function(err, result)
    if err or not result or not result.contents then
      vim.notify("No documentation found for " .. word)
      return
    end
    local lines = vim.lsp.util.convert_input_to_markdown_lines(result.contents)
    vim.cmd("botright vnew")
    local doc = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_set_lines(doc, 0, -1, false, lines)
    vim.bo[doc].buftype = "nofile"
    vim.bo[doc].bufhidden = "wipe"
    vim.bo[doc].filetype = "markdown"
    vim.bo[doc].modifiable = false
    pcall(vim.api.nvim_buf_set_name, doc, "hover: " .. word .. " #" .. doc)
    vim.keymap.set("n", "q", "<cmd>close<cr>", { buffer = doc, desc = "Close" })
    vim.cmd.wincmd("p")
  end, buf)
end

-- Copilot ----------------------------------------------------------------
-- Off by default. The first toggle starts Copilot; each toggle turns it
-- on or off in the current buffer only (like M-x copilot-mode).

local copilot_started = false

function M.toggle_copilot()
  local buf = vim.api.nvim_get_current_buf()
  if not copilot_started then
    require("copilot").setup({
      should_attach = function(b)
        return vim.b[b].copilot_enabled == true
      end,
      panel = { enabled = false },
      suggestion = {
        auto_trigger = true,
        keymap = {
          accept = "<M-CR>",
          accept_word = "<M-w>",
          accept_line = "<M-l>",
          next = "<M-]>",
          prev = "<M-[>",
          dismiss = "<C-]>",
        },
      },
    })
    copilot_started = true
  end

  local command = require("copilot.command")
  if vim.b[buf].copilot_enabled then
    vim.b[buf].copilot_enabled = false
    command.detach()
    vim.notify("Copilot off in this buffer")
  else
    vim.b[buf].copilot_enabled = true
    command.attach({ force = true, bufnr = buf })
    vim.notify("Copilot on in this buffer")
  end
end

return M
