local M = {}

local nf = vim.fn.nr2char -- Nerd Font icon from its codepoint

M.icons = {
  diagnostics = { Error = nf(0xf057) .. " ", Warn = nf(0xf071) .. " ", Hint = nf(0xf0eb) .. " ", Info = nf(0xf05a) .. " " },
  git = { added = nf(0xf0fe) .. " ", modified = nf(0xf14b) .. " ", removed = nf(0xf146) .. " " },
  clock = nf(0xf43a),
  fold_open = nf(0xf47c),
  fold_closed = nf(0xf460),
  tab_left = nf(0xe0ba),
  tab_right = nf(0xe0b8),
  terminal = nf(0xf489),
  file = nf(0xf15b),
}

---------------------------------------------------------------------------
-- Project root (like LazyVim): LSP root -> .git / lua -> cwd
---------------------------------------------------------------------------

local function norm(path)
  path = vim.fs.normalize(path)
  return vim.uv.fs_realpath(path) or path
end

function M.cwd()
  return norm(vim.uv.cwd() or vim.fn.getcwd())
end

---@param buf? integer
---@return string
function M.root(buf)
  buf = (buf == nil or buf == 0) and vim.api.nvim_get_current_buf() or buf
  local name = vim.api.nvim_buf_get_name(buf)
  local path = name ~= "" and vim.bo[buf].buftype == "" and norm(name) or nil

  -- 1. LSP root, if the file is inside it
  if path then
    for _, client in ipairs(vim.lsp.get_clients({ bufnr = buf })) do
      local root = client.root_dir or (client.config and client.config.root_dir)
      if type(root) == "string" then
        root = norm(root)
        if path:find(root, 1, true) == 1 then
          return root
        end
      end
    end
  end

  -- 2. nearest .git or lua directory upwards
  local found = vim.fs.root(path or M.cwd(), { ".git", "lua" })
  if found then
    return norm(found)
  end

  -- 3. current working directory
  return M.cwd()
end

---------------------------------------------------------------------------
-- fzf-lua picker from the project root (root = false: from cwd)
---------------------------------------------------------------------------

---@param command string fzf-lua command, e.g. "files", "live_grep"
---@param opts? table { root = false } or other fzf-lua options
function M.pick(command, opts)
  return function()
    opts = vim.deepcopy(opts or {})
    local use_root = opts.root ~= false
    opts.root = nil
    if opts.cwd == nil then
      opts.cwd = use_root and M.root() or M.cwd()
    end
    require("fzf-lua")[command](opts)
  end
end

---------------------------------------------------------------------------
-- Lualine components
---------------------------------------------------------------------------

--- Project name, when the root is not the cwd
function M.lualine_root_dir()
  local function get()
    local cwd, root = M.cwd(), M.root()
    if root == cwd then
      return nil
    end
    return vim.fs.basename(root)
  end
  return {
    function()
      return "󱉭 " .. (get() or "")
    end,
    cond = function()
      return get() ~= nil
    end,
    color = function()
      return { fg = Snacks.util.color("Special") }
    end,
  }
end

--- Shortened file path: src/…/components/Button.tsx
function M.lualine_pretty_path(opts)
  opts = vim.tbl_extend("force", { length = 3, modified_hl = "MatchParen", filename_hl = "Bold" }, opts or {})
  return function(self)
    local path = vim.fn.expand("%:p") --[[@as string]]
    if path == "" then
      return ""
    end
    path = norm(path)
    local root = M.root()
    local cwd = M.cwd()
    if path:find(cwd, 1, true) == 1 then
      path = path:sub(#cwd + 2)
    elseif path:find(root, 1, true) == 1 then
      path = path:sub(#root + 2)
    end

    local parts = vim.split(path, "[\\/]")
    if opts.length > 0 and #parts > opts.length then
      parts = { parts[1], "…", unpack(parts, #parts - opts.length + 2, #parts) }
    end

    local hl = "lualine_c_normal"
    if self and self.options and self.options.section then
      hl = "lualine_" .. self.options.section .. "_normal"
    end

    local filename = table.remove(parts)
    local dir = #parts > 0 and (table.concat(parts, "/") .. "/") or ""
    local file_hl = vim.bo.modified and opts.modified_hl or opts.filename_hl
    local result = dir .. "%#" .. file_hl .. "#" .. filename .. "%#" .. hl .. "#"
    if vim.bo.readonly or not vim.bo.modifiable then
      result = result .. " 󰌾 "
    end
    return result
  end
end

---------------------------------------------------------------------------
-- Copy helpers (ideas from craftzdog)
---------------------------------------------------------------------------

--- Relative (or absolute) path + line number to the clipboard: src/app.ts:42
function M.yank_path_with_line(absolute)
  local path = absolute and vim.fn.expand("%:p") or vim.fn.expand("%:.")
  local text = ("%s:%d"):format(path, vim.fn.line("."))
  vim.fn.setreg("+", text)
  vim.notify("Copied: " .. text)
end

--- Copy the selection as a Markdown code block, with path and line numbers
function M.copy_as_codeblock()
  local s, e = vim.fn.line("'<"), vim.fn.line("'>")
  local lines = vim.api.nvim_buf_get_lines(0, s - 1, e, false)
  local ft = vim.bo.filetype
  local header = ("%s:%d-%d"):format(vim.fn.expand("%:."), s, e)
  local text = header .. "\n```" .. ft .. "\n" .. table.concat(lines, "\n") .. "\n```\n"
  vim.fn.setreg("+", text)
  vim.notify(("Copied code block (%d lines)"):format(#lines))
end

return M
