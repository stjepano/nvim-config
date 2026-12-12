-- clangd via Neovim's built-in LSP client (the Eglot equivalent).
-- clangd reads compile_commands.json for include paths and flags, and
-- ~/.clang-format (or the project's) for formatting.

vim.lsp.config("clangd", {
  cmd = {
    "clangd",
    "--limit-results=15",        -- at most 15 completion items
    "--header-insertion=never",  -- accepting an item never adds an #include
  },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
})
vim.lsp.enable("clangd")

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
})

-- Completion trigger, like Corfu: ask the server after a pause once the
-- word before the cursor has 2+ characters, or right after `.` / `->`.
-- Blank lines and fresh newlines never open the menu.
local complete_delay_ms = 200
local complete_min_chars = 2
local complete_timer = assert(vim.uv.new_timer())
local skip_next_change = false

local function should_complete()
  if vim.fn.mode() ~= "i" or vim.fn.pumvisible() == 1 then
    return false
  end
  local col = vim.api.nvim_win_get_cursor(0)[2]
  local before = vim.api.nvim_get_current_line():sub(1, col)
  if before:match("%.$") or before:match("%->$") then
    return true
  end
  local word = before:match("[%w_]+$")
  return word ~= nil and #word >= complete_min_chars and not word:match("^%d")
end

local function setup_completion_trigger(buf)
  local group = vim.api.nvim_create_augroup("config_complete_" .. buf, { clear = true })
  vim.api.nvim_create_autocmd("TextChangedI", {
    group = group,
    buffer = buf,
    callback = function()
      complete_timer:stop()
      if skip_next_change then
        skip_next_change = false
        return
      end
      complete_timer:start(complete_delay_ms, 0, vim.schedule_wrap(function()
        if vim.api.nvim_get_current_buf() == buf and should_complete() then
          vim.lsp.completion.get()
        end
      end))
    end,
  })
  -- Accepting an item changes the text; don't reopen the menu for it
  vim.api.nvim_create_autocmd("CompleteDone", {
    group = group,
    buffer = buf,
    callback = function()
      if vim.v.event.reason == "accept" then
        skip_next_change = true
      end
    end,
  })
  vim.api.nvim_create_autocmd("InsertLeave", {
    group = group,
    buffer = buf,
    callback = function()
      complete_timer:stop()
      skip_next_change = false
    end,
  })
end

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config_lsp", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- Completion items from the server, applied with their side effects
    -- (such as snippet placeholders) when accepted
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, buf)
      setup_completion_trigger(buf)
    end

    -- Format the whole buffer on save
    if client:supports_method("textDocument/formatting") then
      vim.api.nvim_create_autocmd("BufWritePre", {
        group = vim.api.nvim_create_augroup("config_format_" .. buf, { clear = true }),
        buffer = buf,
        callback = function()
          vim.lsp.buf.format({ bufnr = buf, id = client.id, timeout_ms = 2000 })
        end,
      })
    end
  end,
})
