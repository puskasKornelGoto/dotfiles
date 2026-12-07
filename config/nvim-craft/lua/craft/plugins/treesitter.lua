-- Treesitter (main branch): parser install, highlighting, indentation.
-- Compiling parsers needs the tree-sitter CLI, which mason installs.
local TS = require("nvim-treesitter")

local parsers = {
  -- main languages
  "rust", "go", "gomod", "gosum", "python", "typescript", "tsx", "javascript", "jsdoc",
  "c_sharp", "sql", "html", "css", "scss", "elm",
  -- extras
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
  -- on first start, wait until mason has installed the tree-sitter CLI
  vim.api.nvim_create_autocmd("User", {
    pattern = "MasonToolsUpdateCompleted",
    once = true,
    callback = function()
      vim.schedule(install)
    end,
  })
end

-- Highlighting and indentation for every filetype with a parser
vim.api.nvim_create_autocmd("FileType", {
  group = vim.api.nvim_create_augroup("craft_treesitter", { clear = true }),
  callback = function(ev)
    local lang = vim.treesitter.language.get_lang(ev.match)
    if not lang or not vim.treesitter.language.add(lang) then
      return
    end
    pcall(vim.treesitter.start, ev.buf, lang)
    if require("craft.indent").supports(ev.match) then
      -- JS/TS: treesitter, with a fallback for incomplete code (see craft/indent.lua)
      vim.bo[ev.buf].indentexpr = "v:lua.require'craft.indent'.indentexpr()"
    elseif vim.treesitter.query.get(lang, "indents") then
      -- only if the language has treesitter indent queries; otherwise keep vim's own
      vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
  end,
})
