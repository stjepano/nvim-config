-- Replace the function name under the cursor with its full signature:
-- return type, name and one parameter per line, ready to be filled in.
-- Port of my-insert-function-signature from ~/.emacs.d/init.el; it reads
-- the same clangd hover text.
local M = {}

local dropped_specifiers = {
  static = true, extern = true, inline = true, __inline = true, __inline__ = true,
  virtual = true, explicit = true, friend = true,
  ["public:"] = true, ["protected:"] = true, ["private:"] = true,
}

local function trim(s)
  return (s:gsub("^%s+", ""):gsub("%s+$", ""))
end

-- Parse clangd hover markdown into kind, name and the declaration (the
-- last code block, joined into one line).
local function parse_hover(markdown)
  local kind, name = markdown:match("^### (.-) `([^`]+)`")
  if not kind then
    kind, name = markdown:match("\n### (.-) `([^`]+)`")
  end
  if not kind then
    return nil
  end
  local code
  for block in markdown:gmatch("```%w*\n(.-)\n```") do
    code = block
  end
  if not code then
    return nil
  end
  local lines = {}
  for line in code:gmatch("[^\n]+") do
    line = trim(line)
    if line ~= "" and not line:match("^//") then
      table.insert(lines, line)
    end
  end
  return kind, name, table.concat(lines, " ")
end

-- Split text at commas that are not inside brackets.
local function split_top_level(text, angle_brackets)
  local parts, depth, start = {}, 0, 1
  for i = 1, #text do
    local c = text:sub(i, i)
    if c == "(" or c == "[" or c == "{" then
      depth = depth + 1
    elseif c == ")" or c == "]" or c == "}" then
      depth = depth - 1
    elseif angle_brackets and c == "<" then
      depth = depth + 1
    elseif angle_brackets and c == ">" and text:sub(i - 1, i - 1) ~= "-" then
      depth = depth - 1
    elseif c == "," and depth == 0 then
      table.insert(parts, trim(text:sub(start, i - 1)))
      start = i + 1
    end
  end
  table.insert(parts, trim(text:sub(start)))
  local result = {}
  for _, p in ipairs(parts) do
    if p ~= "" then
      table.insert(result, p)
    end
  end
  return result
end

-- Split a declaration around NAME's parameter list:
-- returns prefix, params, suffix, or nil when NAME has no parameter list.
local function split_declaration(decl, name)
  local pattern = "%f[%w_]" .. vim.pesc(name) .. "%f[^%w_]%s*%("
  local name_start, open = decl:find(pattern)
  if not name_start then
    return nil
  end
  local depth, close = 0, nil
  for i = open, #decl do
    local c = decl:sub(i, i)
    if c == "(" then
      depth = depth + 1
    elseif c == ")" then
      depth = depth - 1
      if depth == 0 then
        close = i
        break
      end
    end
  end
  if not close then
    return nil
  end
  local cpp = vim.bo.filetype == "cpp"
  return trim(decl:sub(1, name_start - 1)),
    split_top_level(decl:sub(open + 1, close - 1), cpp),
    trim(decl:sub(close + 1))
end

function M.insert()
  local buf = vim.api.nvim_get_current_buf()
  local client = vim.lsp.get_clients({ bufnr = buf, method = "textDocument/hover" })[1]
  if not client then
    vim.notify("No language server is running in this buffer", vim.log.levels.WARN)
    return
  end

  -- Bounds of the identifier under (or just before) the cursor
  local row, col = unpack(vim.api.nvim_win_get_cursor(0)) -- col is 0-based
  local line = vim.api.nvim_get_current_line()
  local s, e = col + 1, col + 1
  if not line:sub(s, s):match("[%w_]") and s > 1 and line:sub(s - 1, s - 1):match("[%w_]") then
    s, e = s - 1, s - 1
  end
  if not line:sub(s, s):match("[%w_]") then
    vim.notify("No function name under the cursor", vim.log.levels.WARN)
    return
  end
  while s > 1 and line:sub(s - 1, s - 1):match("[%w_]") do
    s = s - 1
  end
  while e < #line and line:sub(e + 1, e + 1):match("[%w_]") do
    e = e + 1
  end
  local word = line:sub(s, e)

  -- Ask the server about the start of the identifier
  local params = {
    textDocument = vim.lsp.util.make_text_document_params(buf),
    position = { line = row - 1, character = vim.str_utfindex(line, client.offset_encoding, s - 1) },
  }
  local response = client:request_sync("textDocument/hover", params, 2000, buf)
  local result = response and response.result
  local markdown
  if result and result.contents then
    local contents = result.contents
    if type(contents) == "string" then
      markdown = contents
    elseif contents.value then
      markdown = contents.value
    elseif vim.islist(contents) then
      markdown = table.concat(vim.tbl_map(function(c)
        return type(c) == "string" and c or c.value
      end, contents), "\n")
    end
  end

  local kind, name, decl
  if markdown then
    kind, name, decl = parse_hover(markdown)
  end
  local macro = kind == "macro"
  local prefix, args, suffix
  if kind and (macro or kind:find("function") or kind:find("method")
      or kind:find("constructor") or kind:find("destructor")) then
    prefix, args, suffix = split_declaration(decl, name)
  end
  if not prefix then
    vim.notify("No function signature found for " .. word)
    return
  end

  -- Drop storage-class words; macros get no return type
  if macro then
    prefix = ""
  else
    local words = vim.split(prefix, "%s+", { trimempty = true })
    while words[1] and dropped_specifiers[words[1]] do
      table.remove(words, 1)
    end
    prefix = table.concat(words, " ")
  end
  local head
  if prefix == "" then
    head = name
  elseif prefix:match("[*&]$") then
    head = prefix .. name
  else
    head = prefix .. " " .. name
  end

  -- Build the lines: one parameter per line
  local text = { head .. "(" }
  for i, arg in ipairs(args) do
    if i == 1 then
      text[1] = text[1] .. arg
    else
      text[#text] = text[#text] .. ","
      table.insert(text, arg)
    end
  end
  text[#text] = text[#text] .. ")"
  if not macro and suffix ~= "" then
    text[#text] = text[#text] .. " " .. suffix
  end

  -- Also replace an empty "()" typed right after the name
  local after = line:sub(e + 1):match("^%s*%(%s*%)")
  if after then
    e = e + #after
  end

  vim.api.nvim_buf_set_text(buf, row - 1, s - 1, row - 1, e, text)
  local last = row + #text - 1
  if #text > 1 then
    vim.cmd(("silent keepjumps %d,%dnormal! =="):format(row + 1, last))
  end

  -- Cursor on the first parameter
  local first = vim.api.nvim_buf_get_lines(buf, row - 1, row, false)[1]
  local at = first:find(head .. "(", 1, true)
  if at then
    vim.api.nvim_win_set_cursor(0, { row, at - 1 + #head + 1 })
  end
end

return M
