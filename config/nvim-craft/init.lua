-- nvim-craft: LazyVim nélküli, craftzdog-stílusú config (vim.pack, natív LSP).
-- Indítás: NVIM_APPNAME=nvim-craft nvim   (alias: vc)
--
-- Szerkezet:
--   lua/craft/options.lua     beállítások (leader, sorszámok, ...)
--   lua/craft/keymaps.lua     általános billentyűk
--   lua/craft/autocmds.lua    autocommandok
--   lua/craft/util.lua        root keresés, ikonok, segédfüggvények
--   lua/craft/kanso-vivid.lua az élénkített Kanso téma
--   lua/craft/tabline.lua     tabline (csak ha több vim tab van)
--   lua/craft/plugins/*.lua   pluginok (vim.pack) és beállításaik
--   after/lsp/*.lua           nyelvszerverenkénti LSP beállítások

if vim.loader then
  vim.loader.enable()
end

require("craft.options")
require("craft.autocmds")
require("craft.keymaps")
require("craft.plugins")
