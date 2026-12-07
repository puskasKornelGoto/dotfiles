-- Kanso Vivid (nvim-craft): a Kanso colorscheme élénkebb színekkel.
--
-- A Kanso eredeti akcentszíneit HSL-ben átszámolja: megnöveli a telítettséget
-- (amount) és kicsit világosít (lighten). A háttér-, előtér- és szürke színek
-- (bg, fg, gray*, komment) változatlanok maradnak.
--
-- Élő hangolás:
--   :KansoVivid                 -> kiírja az aktuális értékeket
--   :KansoVivid 0.5             -> telítettség-növelés 0..1
--   :KansoVivid 0.5 0.05        -> telítettség + világosítás (-1..1)
--   :KansoVivid theme=zen       -> téma variáns (ink | zen | mist)
-- Ha megvan a jó érték, írd be lent az M.opts-ba.

local M = {}

M.opts = {
  theme = "ink", -- ink | zen | mist
  amount = 0.35, -- telítettség: a maradék telítettség ekkora részével nő (0 = eredeti)
  lighten = 0.03, -- világosítás: a lightness ennyivel közelít a 0.75-höz (negatív = sötétít)
}

-- Kézzel választott színek: ezek felülírják a számítottakat.
-- Pl. M.manual = { violet2 = "#9d8cff" }
M.manual = {}

-- Kiemelő szín: a Rex blokk-kurzor színe
M.accent = "#deab6c"

-- Highlight felülírások a téma fölött (átlátszó háttérhez igazítva)
function M.highlights(colors)
  local border = colors.palette.gray4
  return {
    -- aktív sor száma a kurzor színével
    CursorLineNr = { fg = M.accent, bold = true },
    -- lebegő ablakok kerete látható legyen az átlátszó háttéren
    FloatBorder = { fg = border, bg = "NONE" },
    FloatTitle = { fg = M.accent, bg = "NONE", bold = true },
    -- a ":" lebegő cmdline kerete
    TinyCmdlineBorder = { fg = M.accent, bg = "NONE" },
    TinyCmdlineTitle = { fg = M.accent, bg = "NONE", bold = true },
  }
end

-- A Kanso eredeti akcentszínei (kanso.nvim lua/kanso/colors.lua).
local base = {
  red = "#C34043",
  red2 = "#E46876",
  red3 = "#c4746e",
  yellow = "#DCA561",
  yellow2 = "#E6C384",
  yellow3 = "#c4b28a",
  green = "#98BB6C",
  green2 = "#87a987",
  green3 = "#8a9a7b",
  green4 = "#6A9589",
  green5 = "#7AA89F",
  blue = "#7FB4CA",
  blue2 = "#658594",
  blue3 = "#8ba4b0",
  blue4 = "#8ea4a2",
  violet = "#938AA9",
  violet2 = "#8992a7",
  violet3 = "#949fb5",
  pink = "#a292a3",
  orange = "#b6927b",
  orange2 = "#b98d7b",
  aqua = "#8ea4a2",
  gitGreen = "#76946A",
  gitRed = "#C34043",
  gitYellow = "#DCA561",
}

---------------------------------------------------------------------------
-- Színkonverzió
---------------------------------------------------------------------------

local function hex_to_rgb(hex)
  hex = hex:gsub("#", "")
  return tonumber(hex:sub(1, 2), 16) / 255, tonumber(hex:sub(3, 4), 16) / 255, tonumber(hex:sub(5, 6), 16) / 255
end

local function rgb_to_hex(r, g, b)
  local function c(x)
    return math.floor(math.max(0, math.min(1, x)) * 255 + 0.5)
  end
  return string.format("#%02x%02x%02x", c(r), c(g), c(b))
end

local function rgb_to_hsl(r, g, b)
  local max, min = math.max(r, g, b), math.min(r, g, b)
  local l = (max + min) / 2
  if max == min then
    return 0, 0, l
  end
  local d = max - min
  local s = l > 0.5 and d / (2 - max - min) or d / (max + min)
  local h
  if max == r then
    h = (g - b) / d + (g < b and 6 or 0)
  elseif max == g then
    h = (b - r) / d + 2
  else
    h = (r - g) / d + 4
  end
  return h / 6, s, l
end

local function hue_to_rgb(p, q, t)
  if t < 0 then t = t + 1 end
  if t > 1 then t = t - 1 end
  if t < 1 / 6 then return p + (q - p) * 6 * t end
  if t < 1 / 2 then return q end
  if t < 2 / 3 then return p + (q - p) * (2 / 3 - t) * 6 end
  return p
end

local function hsl_to_rgb(h, s, l)
  if s == 0 then
    return l, l, l
  end
  local q = l < 0.5 and l * (1 + s) or l + s - l * s
  local p = 2 * l - q
  return hue_to_rgb(p, q, h + 1 / 3), hue_to_rgb(p, q, h), hue_to_rgb(p, q, h - 1 / 3)
end

--- Egy szín élénkítése.
---@param hex string
---@param amount number 0..1, a telítettség a maradék (1 - s) ekkora részével nő
---@param lighten number -1..1, a lightness ennyivel közelít a 0.75-höz
function M.vivid(hex, amount, lighten)
  local h, s, l = rgb_to_hsl(hex_to_rgb(hex))
  s = s + (1 - s) * amount
  l = l + (0.75 - l) * lighten
  return rgb_to_hex(hsl_to_rgb(h, s, l))
end

--- Az élénkített paletta (a kézi színekkel együtt).
function M.palette(amount, lighten)
  local pal = {}
  for name, hex in pairs(base) do
    pal[name] = M.vivid(hex, amount, lighten)
  end
  return vim.tbl_extend("force", pal, M.manual)
end

---------------------------------------------------------------------------
-- Betöltés
---------------------------------------------------------------------------

function M.load(opts)
  M.opts = vim.tbl_extend("force", M.opts, opts or {})
  local o = M.opts

  require("kanso").setup({
    theme = o.theme,
    background = { dark = o.theme, light = "pearl" },
    foreground = "default", -- a saját palettánkat használja, nem a beépített "saturated"-et
    transparent = true, -- a Rex glass háttere átlátszik
    colors = {
      palette = M.palette(o.amount, o.lighten),
    },
    overrides = M.highlights,
  })
  vim.cmd.colorscheme("kanso-" .. o.theme)
end

vim.api.nvim_create_user_command("KansoVivid", function(cmd)
  local new = {}
  local nums = {}
  for _, arg in ipairs(cmd.fargs) do
    local theme = arg:match("^theme=(%a+)$")
    if theme then
      new.theme = theme
    elseif tonumber(arg) then
      table.insert(nums, tonumber(arg))
    end
  end
  new.amount = nums[1]
  new.lighten = nums[2]

  if next(new) then
    M.load(new)
  end
  vim.notify(
    string.format("Kanso Vivid: theme=%s amount=%.2f lighten=%.2f", M.opts.theme, M.opts.amount, M.opts.lighten),
    vim.log.levels.INFO
  )
end, { nargs = "*", desc = "Kanso Vivid hangolás: [amount] [lighten] [theme=ink|zen|mist]" })

return M
