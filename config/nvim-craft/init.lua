-- nvim-craft: LazyVim-free, craftzdog-style config (vim.pack, native LSP).
-- Start: nvimc   (= NVIM_APPNAME=nvim-craft nvim)
--
-- Layout:
--   lua/craft/options.lua     options (leader, line numbers, ...)
--   lua/craft/keymaps.lua     general keymaps
--   lua/craft/autocmds.lua    autocommands
--   lua/craft/util.lua        root detection, icons, helpers
--   lua/craft/indent.lua      JS/TS indentexpr (treesitter + built-in fallback)
--   lua/craft/kanso-vivid.lua the vivid Kanso colorscheme
--   lua/craft/tabline.lua     buffer tabline (only with 2+ open files)
--   lua/craft/plugins/*.lua   plugins (vim.pack) and their setup
--   after/lsp/*.lua           per-server LSP settings

if vim.loader then
  vim.loader.enable()
end

require("craft.options")
require("craft.autocmds")
require("craft.keymaps")
require("craft.plugins")
