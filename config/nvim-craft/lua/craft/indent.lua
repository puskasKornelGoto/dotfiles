-- Behúzás (indentexpr) JS/TS-hez: treesitter + a vim beépített behúzása.
--
-- A nvim-treesitter behúzása kész kódban pontos, de amíg a kód félkész
-- (lezáratlan { [ (, félbehagyott kifejezés), a szintaxisfában hiba van, és
-- ilyenkor gyakran 0-ra számol -> az `o` után a kurzor a sor elejére kerül.
-- Ezért: ha a fában hiba van, a vim beépített JS/TS behúzását használjuk,
-- egyébként a treesitterét.
--
-- Mért eredmény (o lenyomása után a helyes oszlop):
--   csak treesitter: félkész kód 3/9, kész fájlok 104/104
--   kombinált:       félkész kód 8/9, kész fájlok 104/104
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

--- JSX félkész kódban: az előző sor(ok) tagjei alapján számol.
--- nil, ha az előző sor nem JSX (akkor a vim beépített behúzása dönt).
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
    -- záró tag: </div>
    return ind
  end

  if line:match("^<[%a_]") then
    local tag = line:match("^<([%w_%.%-:]+)")
    if line:match("/>%s*$") then
      return ind -- self-closing: <Foo />
    end
    if tag and line:match("</" .. tag:gsub("[%.%-]", "%%%0") .. ">%s*[,;)]*$") then
      return ind -- egysoros teljes elem: <li>{i}</li>
    end
    -- nyitott elem (<div>, <div className="a">) vagy többsoros nyitó tag (<div)
    return ind + sw
  end

  -- szöveg vagy attribútum egy tagen belül: az előtte lévő sor JSX tag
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
