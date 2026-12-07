-- Treesitter (main ág): parserek telepítése, kiemelés, behúzás.
-- A parserek fordításához a tree-sitter CLI kell, ezt a mason telepíti.
local TS = require("nvim-treesitter")

local parsers = {
  -- a te nyelveid
  "rust", "go", "gomod", "gosum", "python", "typescript", "tsx", "javascript", "jsdoc",
  "c_sharp", "sql", "html", "css", "scss", "elm",
  -- kiegészítők
  "json", "yaml", "toml", "markdown", "markdown_inline", "lua", "luadoc", "vim", "vimdoc",
  "query", "regex", "bash", "dockerfile", "diff", "git_config", "gitcommit", "git_rebase",
  "gitignore", "printf", "xml",
}

local function install()
  TS.install(parsers)
end

if vim.fn.executable("tree-sitter") == 1 then
  install()
else
  -- első indításkor megvárjuk, amíg a mason feltelepíti a tree-sitter CLI-t
  vim.api.nvim_create_autocmd("User", {
    pattern = "MasonToolsUpdateCompleted",
    once = true,
    callback = function()
      vim.schedule(install)
    end,
  })
end

-- Kiemelés és behúzás minden fájltípusra, aminek van parsere
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("craft_treesitter", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    pcall(vim.treesitter.start, ev.buf, lang)
    if require("craft.indent").supports(ev.match) then
      -- JS/TS: treesitter, de félkész kódnál a vim beépített behúzása (lásd craft/indent.lua)
      vim.bo[ev.buf].indentexpr = "v:lua.require'craft.indent'.indentexpr()"
    elseif vim.treesitter.query.get(lang, "indents") then
      -- csak ha a nyelvhez van treesitter indent szabály; különben marad a vim sajátja
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
