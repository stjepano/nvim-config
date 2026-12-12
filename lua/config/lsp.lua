-- clangd via Neovim's built-in LSP client (the Eglot equivalent).
-- clangd reads compile_commands.json for include paths and flags, and
-- ~/.clang-format (or the project's) for formatting.

vim.lsp.config("clangd", {
  cmd = { "clangd" },
  filetypes = { "c", "cpp", "objc", "objcpp" },
  root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
})
vim.lsp.enable("clangd")

vim.diagnostic.config({
  virtual_text = true,
  severity_sort = true,
})

vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("config_lsp", { clear = true }),
  callback = function(args)
    local buf = args.buf
    local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

    -- Completion items from the server, applied with their side effects
    -- (e.g. adding #include) when accepted. The popup itself comes from
    -- 'autocomplete' in options.lua; "o" makes it ask the server.
    if client:supports_method("textDocument/completion") then
      vim.lsp.completion.enable(true, client.id, buf)
      vim.bo[buf].complete = "o,.^5"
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
