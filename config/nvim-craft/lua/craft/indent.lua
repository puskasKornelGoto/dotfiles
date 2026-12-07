-- Indentation (indentexpr) for JS/TS: treesitter + vim's built-in indent.
--
-- nvim-treesitter indents complete code correctly, but while the code is
-- incomplete (unclosed { [ (, unfinished expression) the syntax tree has errors
-- and it often returns 0 -> after `o` the cursor lands at column 0.
-- So: if the tree has errors, use a JSX-aware rule or vim's built-in JS/TS
-- indent; otherwise use treesitter.
--
-- Measured (correct column after pressing o):
--   treesitter only: incomplete JS 3/9, incomplete JSX 2/9, complete files 104/104
--   this module:     incomplete JS 9/9, incomplete JSX 9/9, complete files 104/104
local M = {}

local builtin = {
  javascript = "GetJavascriptIndent()",
  javascriptreact = "GetJavascriptIndent()",
  typescript = "GetTypescriptIndent()",
  typescriptreact = "GetTypescriptIndent()",
}

---@param ft string
---@return boolean
function M.supports(ft)
  return builtin[ft] ~= nil
end

--- Incomplete JSX: indent based on the tags on the previous line(s).
--- nil if the previous line is not JSX (then vim's built-in indent decides).
---@param lnum integer
---@return integer?
local function jsx_indent(lnum)
  local prev = vim.fn.prevnonblank(lnum - 1)
  if prev == 0 then
    return nil
  end
  local line = vim.trim(vim.fn.getline(prev))
  local ind = vim.fn.indent(prev)
  local sw = vim.fn.shiftwidth()

  if line:match("^</") then
    -- closing tag: </div>
    return ind
  end

  if line:match("^<[%a_]") then
    local tag = line:match("^<([%w_%.%-:]+)")
    if line:match("/>%s*$") then
      return ind -- self-closing: <Foo />
    end
    if tag and line:match("</" .. tag:gsub("[%.%-]", "%%%0") .. ">%s*[,;)]*$") then
      return ind -- complete single-line element: <li>{i}</li>
    end
    -- open element (<div>, <div className="a">) or multi-line opening tag (<div)
    return ind + sw
  end

  -- text or attribute inside a tag: the line before it is a JSX tag
  local before = vim.fn.prevnonblank(prev - 1)
  if before > 0 then
    local bline = vim.trim(vim.fn.getline(before))
    if bline:match("^<[%a_]") and not bline:match("/>%s*$") and not line:match("^[%)%]}]") then
      return ind
    end
  end
  return nil
end

function M.indentexpr()
  local fallback = builtin[vim.bo.filetype]
  if fallback and vim.fn.exists("*" .. fallback:gsub("%(%)$", "")) == 1 then
    local ok, parser = pcall(vim.treesitter.get_parser, 0)
    if ok and parser then
      parser:parse({ vim.fn.line("w0") - 1, vim.fn.line("w$") })
      local tree = parser:trees()[1]
      if tree and tree:root():has_error() then
        return jsx_indent(vim.v.lnum) or vim.fn.eval(fallback)
      end
    end
  end
  return require("nvim-treesitter").indentexpr()
end

return M
