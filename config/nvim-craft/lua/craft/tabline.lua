-- Top bar in craftzdog's style (slanted edges, icon, highlighted active tab), but it
-- shows the open FILES (buffers), like LazyVim's bufferline.
--   - only visible with at least 2 open files (or 2 vim tabs)
--   - click a tab to switch
--   - with several vim tabs, the right side shows "tab 1/2"
-- Switch: <S-h> / <S-l>, [b / ]b, close: <leader>bd
local M = {}

local I = require("craft.util").icons
local LEFT, RIGHT = I.tab_left, I.tab_right
local MAX_LEN, TRUNC = 20, 17

-- Highlight groups of the tabline. They are also passed to kanso as overrides
-- (see kanso-vivid.lua), because kanso reloads itself with `hi clear` when the
-- terminal reports its background, without firing ColorScheme.
function M.highlights(colors)
  local accent = require("craft.kanso-vivid").accent
  local ui = colors and colors.theme and colors.theme.ui
  local inactive_bg = ui and ui.bg_p2 or "#22262D"
  local inactive_fg = ui and ui.fg_dim or "#A4A7A4"
  local dark = ui and ui.bg_m3 or "#14171d"
  return {
    TabLineActive = { fg = dark, bg = accent, bold = true },
    TabLineInactive = { fg = inactive_fg, bg = inactive_bg },
    TabLineSepActive = { fg = accent, bg = "NONE" },
    TabLineSepInactive = { fg = inactive_bg, bg = "NONE" },
    TabLineFill = { bg = "NONE" },
    TabLineTabs = { fg = inactive_fg, bg = "NONE", italic = true },
  }
end

function M.set_hl()
  local ok, colors = pcall(function()
    return require("kanso.colors").setup()
  end)
  for name, hl in pairs(M.highlights(ok and colors or nil)) do
    vim.api.nvim_set_hl(0, name, hl)
  end
end

local function listed_buffers()
  return vim.tbl_filter(function(b)
    return vim.bo[b].buflisted
  end, vim.api.nvim_list_bufs())
end

local function buf_label(bufnr)
  local name = vim.api.nvim_buf_get_name(bufnr)
  if vim.bo[bufnr].buftype == "terminal" then
    return "[Terminal]", I.terminal
  elseif name == "" then
    return "[No Name]", I.file
  end
  local file = vim.fn.fnamemodify(name, ":t")
  local icon = _G.MiniIcons and MiniIcons.get("file", file) or I.file
  if #file > MAX_LEN then
    file = file:sub(1, TRUNC) .. "…"
  end
  return file, icon
end

-- clicking a tab switches to that buffer
function _G.CraftTablineClick(bufnr)
  if vim.api.nvim_buf_is_valid(bufnr) then
    vim.api.nvim_set_current_buf(bufnr)
  end
end

local function render_buf(bufnr, active)
  local file, icon = buf_label(bufnr)
  local mod = vim.bo[bufnr].modified and "[+] " or ""
  local title = "  " .. mod .. icon .. " " .. file .. "  "
  local tab_hl = active and "%#TabLineActive#" or "%#TabLineInactive#"
  local sep_hl = active and "%#TabLineSepActive#" or "%#TabLineSepInactive#"
  return ("%%%d@v:lua.CraftTablineClick@%s%s%s%s%s%s%%X"):format(
    bufnr, sep_hl, LEFT, tab_hl, title:gsub("%%", "%%%%"), sep_hl, RIGHT
  )
end

function M.render()
  local ok, res = pcall(function()
    local cur = vim.api.nvim_get_current_buf()
    local parts = {}
    for _, b in ipairs(listed_buffers()) do
      parts[#parts + 1] = render_buf(b, b == cur)
    end
    local s = table.concat(parts) .. "%#TabLineFill#%="
    local ntabs = vim.fn.tabpagenr("$")
    if ntabs > 1 then
      s = s .. ("%%#TabLineTabs# tab %d/%d "):format(vim.fn.tabpagenr(), ntabs)
    end
    return s
  end)
  return ok and res or "%#TabLineFill#"
end

-- only show it when there is something to switch to
local function update_visibility()
  local show = #listed_buffers() > 1 or vim.fn.tabpagenr("$") > 1
  vim.o.showtabline = show and 2 or 0
end

function M.setup()
  M.set_hl()
  local group = vim.api.nvim_create_augroup("craft_tabline", { clear = true })
  vim.api.nvim_create_autocmd("ColorScheme", { group = group, callback = M.set_hl })
  vim.api.nvim_create_autocmd({ "BufAdd", "BufDelete", "BufWipeout", "BufEnter", "TabNew", "TabClosed", "VimEnter" }, {
    group = group,
    callback = function()
      vim.schedule(update_visibility)
    end,
  })
  vim.o.tabline = "%!v:lua.require('craft.tabline').render()"
  update_visibility()
end

return M
