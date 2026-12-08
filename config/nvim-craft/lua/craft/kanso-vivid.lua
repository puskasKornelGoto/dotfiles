-- Kanso Vivid (nvim-craft): the Kanso colorscheme with more vivid colors.
--
-- Recomputes Kanso's original accent colors in HSL: boosts saturation
-- (amount) and lightens slightly (lighten). Background, foreground and gray
-- colors (bg, fg, gray*, comments) stay unchanged.
--
-- Live tuning:
--   :KansoVivid                 -> print the current values
--   :KansoVivid 0.5             -> saturation boost 0..1
--   :KansoVivid 0.5 0.05        -> saturation + lightening (-1..1)
--   :KansoVivid theme=zen       -> theme variant (ink | zen | mist)
-- Once you like the values, put them into M.opts below.

local M = {}

M.opts = {
  theme = "ink", -- ink | zen | mist
  amount = 0.35, -- saturation grows by this fraction of the remaining saturation (0 = original)
  lighten = 0.03, -- lightness moves this much towards 0.75 (negative = darker)
}

-- Hand-picked colors: these override the computed ones.
-- E.g. M.manual = { violet2 = "#9d8cff" }
M.manual = {}

-- Accent color: the Rex block cursor color
M.accent = "#deab6c"

-- Highlight overrides on top of the theme (tuned for a transparent background)
function M.highlights(colors)
  local border = colors.palette.gray4
  local hl = {
    -- current line number in the cursor color
    CursorLineNr = { fg = M.accent, bold = true },
    -- vertical / horizontal split borders in the same color
    WinSeparator = { fg = M.accent, bg = "NONE" },
    -- ...but neo-tree keeps the theme's original, subtle separator
    NeoTreeWinSeparator = { fg = colors.theme.ui.bg_m3, bg = "NONE" },
    -- make floating window borders visible on the transparent background
    FloatBorder = { fg = border, bg = "NONE" },
    FloatTitle = { fg = M.accent, bg = "NONE", bold = true },
    -- border of the floating ":" cmdline
    TinyCmdlineBorder = { fg = M.accent, bg = "NONE" },
    TinyCmdlineTitle = { fg = M.accent, bg = "NONE", bold = true },
  }
  -- top bar (buffer tabs)
  return vim.tbl_extend("force", hl, require("craft.tabline").highlights(colors))
end

-- Kanso's original accent colors (kanso.nvim lua/kanso/colors.lua).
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
-- Color conversion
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

--- Make a color more vivid.
---@param hex string
---@param amount number 0..1, saturation grows by this fraction of the remainder (1 - s)
---@param lighten number -1..1, lightness moves this much towards 0.75
function M.vivid(hex, amount, lighten)
  local h, s, l = rgb_to_hsl(hex_to_rgb(hex))
  s = s + (1 - s) * amount
  l = l + (0.75 - l) * lighten
  return rgb_to_hex(hsl_to_rgb(h, s, l))
end

--- The vivid palette (including the hand-picked colors).
function M.palette(amount, lighten)
  local pal = {}
  for name, hex in pairs(base) do
    pal[name] = M.vivid(hex, amount, lighten)
  end
  return vim.tbl_extend("force", pal, M.manual)
end

---------------------------------------------------------------------------
-- Loading
---------------------------------------------------------------------------

function M.load(opts)
  M.opts = vim.tbl_extend("force", M.opts, opts or {})
  local o = M.opts

  require("kanso").setup({
    theme = o.theme,
    background = { dark = o.theme, light = "pearl" },
    foreground = "default", -- use our own palette, not the built-in "saturated" one
    transparent = true, -- let the Rex glass background show through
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
end, { nargs = "*", desc = "Kanso Vivid tuning: [amount] [lighten] [theme=ink|zen|mist]" })

return M
