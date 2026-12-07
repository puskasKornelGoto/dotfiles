-- Felső sáv craftzdog stílusában (ferde szélek, ikon, kiemelt aktív fül), de a
-- megnyitott FÁJLOKAT (buffereket) mutatja, mint a LazyVim bufferline-ja.
--   - csak akkor látszik, ha legalább 2 fájl (vagy 2 vim tab) van nyitva
--   - kattintással is lehet váltani
--   - ha több vim tab is van, jobb oldalt kijelzi: "tab 1/2"
-- Váltás: <S-h> / <S-l>, [b / ]b, bezárás: <leader>bd
local M = {}

local I = require("craft.util").icons
local LEFT, RIGHT = I.tab_left, I.tab_right
local MAX_LEN, TRUNC = 20, 17

function M.set_hl()
  local ok, colors = pcall(function()
    return require("kanso.colors").setup()
  end)
  local accent = require("craft.kanso-vivid").accent
  local inactive_bg, inactive_fg, dark
  if ok then
    inactive_bg = colors.theme.ui.bg_p2
    inactive_fg = colors.theme.ui.fg_dim
    dark = colors.theme.ui.bg_m3
  else
    inactive_bg, inactive_fg, dark = "#22262D", "#A4A7A4", "#14171d"
  end
  vim.api.nvim_set_hl(0, "TabLineActive", { fg = dark, bg = accent, bold = true })
  vim.api.nvim_set_hl(0, "TabLineInactive", { fg = inactive_fg, bg = inactive_bg })
  vim.api.nvim_set_hl(0, "TabLineSepActive", { fg = accent, bg = "NONE" })
  vim.api.nvim_set_hl(0, "TabLineSepInactive", { fg = inactive_bg, bg = "NONE" })
  vim.api.nvim_set_hl(0, "TabLineFill", { bg = "NONE" })
  vim.api.nvim_set_hl(0, "TabLineTabs", { fg = inactive_fg, bg = "NONE", italic = true })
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

-- kattintás egy fülre: arra a bufferre vált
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

-- csak akkor mutatjuk, ha van mit váltani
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
