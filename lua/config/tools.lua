-- Small commands used by the key bindings in keymaps.lua.
local M = {}

-- Terminal ---------------------------------------------------------------
-- One terminal, toggled open and closed (like Eat on C-c t). It opens in
-- the window beside the current one, or in a new split to the right when
-- there is none (like C-x 3), and takes the focus.

local term_buf
local term_origin -- the window the terminal was opened from

-- The window showing the terminal in this tab, if any
local function term_win()
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    local win = vim.fn.bufwinid(term_buf)
    if win ~= -1 then
      return win
    end
  end
end

-- The window to the right of the current one, else to the left
local function side_win()
  local current = vim.fn.winnr()
  for _, dir in ipairs({ "l", "h" }) do
    local nr = vim.fn.winnr(dir)
    if nr ~= 0 and nr ~= current then
      return vim.fn.win_getid(nr)
    end
  end
end

-- Undo what opening did: give the window back the buffer the terminal
-- replaced, or close the split that was made for it
local function hide_terminal(win)
  local replaced = vim.w[win].term_replaced
  vim.w[win].term_replaced = nil
  if replaced and vim.api.nvim_buf_is_valid(replaced) then
    vim.api.nvim_win_set_buf(win, replaced)
  elseif #vim.tbl_filter(function(w)
    return vim.api.nvim_win_get_config(w).relative == ""
  end, vim.api.nvim_tabpage_list_wins(0)) > 1 then
    vim.api.nvim_win_hide(win)
  else
    -- The terminal is the only window: show the previous buffer instead
    local alt = vim.fn.bufnr("#")
    if alt > 0 and alt ~= term_buf then
      vim.api.nvim_win_set_buf(win, alt)
    else
      vim.cmd.enew()
    end
  end
  if term_origin and term_origin ~= win and vim.api.nvim_win_is_valid(term_origin) then
    vim.api.nvim_set_current_win(term_origin)
  end
end

function M.toggle_terminal()
  local win = term_win()
  if win then
    if win == vim.api.nvim_get_current_win() then
      hide_terminal(win)
    else
      -- Visible but elsewhere: go to it
      vim.api.nvim_set_current_win(win)
      vim.cmd.startinsert()
    end
    return
  end

  term_origin = vim.api.nvim_get_current_win()
  local target = side_win()
  if target then
    vim.api.nvim_set_current_win(target)
    vim.w[target].term_replaced = vim.api.nvim_win_get_buf(target)
  else
    vim.cmd("rightbelow vsplit")
    vim.w.term_replaced = nil
  end
  if term_buf and vim.api.nvim_buf_is_valid(term_buf) then
    vim.api.nvim_win_set_buf(0, term_buf)
  else
    vim.cmd.terminal()
    term_buf = vim.api.nvim_get_current_buf()
    vim.bo[term_buf].buflisted = false
  end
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

-- Other file (header/implementation) --------------------------------------
-- Like Emacs's find-alternate-file (C-x C-v): for foo.c open foo.h and
-- vice versa. If the file is already shown in a window, go there; else
-- reuse the other window if a split exists, otherwise split vertically.

local header_exts = { "h", "hpp", "hh", "hxx" }
local source_exts = { "c", "cc", "cpp", "cxx" }

function M.other_file()
  local file = vim.api.nvim_buf_get_name(0)
  if file == "" then
    vim.notify("Buffer has no file name", vim.log.levels.WARN)
    return
  end
  local dir = vim.fn.fnamemodify(file, ":h")
  local stem = vim.fn.fnamemodify(file, ":t:r")
  local ext = vim.fn.fnamemodify(file, ":e")

  local candidates = {}
  local groups = { header_exts, source_exts }
  for _, group in ipairs(groups) do
    for _, e in ipairs(group) do
      if e ~= ext then
        table.insert(candidates, dir .. "/" .. stem .. "." .. e)
      end
    end
  end

  local target
  for _, f in ipairs(candidates) do
    if vim.fn.filereadable(f) == 1 then
      target = f
      break
    end
  end
  if not target then
    vim.notify("No header/implementation file found for " .. vim.fn.fnamemodify(file, ":t"),
      vim.log.levels.WARN)
    return
  end

  -- Already visible in some window: just go to it
  local win = vim.fn.bufwinid(vim.fn.bufnr(target))
  if win ~= -1 then
    vim.api.nvim_set_current_win(win)
    return
  end

  if #vim.api.nvim_tabpage_list_wins(0) > 1 then
    vim.cmd.wincmd("w")
  else
    vim.cmd("rightbelow vsplit")
  end
  vim.cmd.edit(vim.fn.fnameescape(target))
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
