-- Plugins: nvim 0.12's built-in plugin manager, vim.pack.
--   <leader>u (or :lua vim.pack.update())   update, after reviewing the changes
--   Versions are pinned in nvim-pack-lock.json (in the config directory).

local function gh(repo)
  return "https://github.com/" .. repo
end

-- Build steps after install/update. This must exist BEFORE vim.pack.add,
-- otherwise it does not run on the first install.
vim.api.nvim_create_autocmd("PackChanged", {
  group = vim.api.nvim_create_augroup("craft_pack_build", { clear = true }),
  callback = function(ev)
    local name, kind, path = ev.data.spec.name, ev.data.kind, ev.data.path
    if kind ~= "install" and kind ~= "update" then
      return
    end
    if name == "avante.nvim" then
      vim.notify("avante.nvim: build (make)...")
      vim.system({ "make" }, { cwd = path }, function(res)
        vim.schedule(function()
          vim.notify(
            "avante.nvim build " .. (res.code == 0 and "done" or ("FAILED:\n" .. (res.stderr or ""))),
            res.code == 0 and vim.log.levels.INFO or vim.log.levels.ERROR
          )
        end)
      end)
    elseif name == "nvim-treesitter" and kind == "update" then
      vim.schedule(function()
        pcall(vim.cmd, "TSUpdate")
      end)
    end
  end,
})

vim.pack.add({
  -- Shared dependencies
  { src = gh("nvim-lua/plenary.nvim") },
  { src = gh("MunifTanjim/nui.nvim") },

  -- UI
  { src = gh("webhooked/kanso.nvim") },
  { src = gh("nvim-mini/mini.icons") },
  { src = gh("folke/snacks.nvim") },
  { src = gh("nvim-lualine/lualine.nvim") },
  { src = gh("folke/which-key.nvim") },
  { src = gh("sphamba/smear-cursor.nvim") },
  { src = gh("rachartier/tiny-cmdline.nvim") },
  { src = gh("nvim-neo-tree/neo-tree.nvim"), version = "v3.x" },
  { src = gh("folke/edgy.nvim") },
  { src = gh("folke/todo-comments.nvim") },
  { src = gh("MeanderingProgrammer/render-markdown.nvim") },

  -- Editing
  { src = gh("ibhagwan/fzf-lua") },
  { src = gh("folke/flash.nvim") },
  { src = gh("gbprod/yanky.nvim") },
  { src = gh("saghen/blink.cmp"), version = vim.version.range("^1") },
  { src = gh("rafamadriz/friendly-snippets") },
  { src = gh("nvim-mini/mini.pairs") },
  { src = gh("nvim-mini/mini.move") },
  { src = gh("nvim-mini/mini.ai") },
  { src = gh("nvim-mini/mini.diff") },
  { src = gh("lewis6991/gitsigns.nvim") },
  { src = gh("stevearc/conform.nvim") },
  { src = gh("nvim-treesitter/nvim-treesitter"), version = "main" },
  { src = gh("nvim-treesitter/nvim-treesitter-context") },
  { src = gh("nvim-treesitter/nvim-treesitter-textobjects"), version = "main" }, -- queries for mini.ai

  -- LSP
  { src = gh("neovim/nvim-lspconfig") },
  { src = gh("mason-org/mason.nvim") },
  { src = gh("WhoIsSethDaniel/mason-tool-installer.nvim") },
  { src = gh("seblyng/roslyn.nvim") },
  { src = gh("b0o/SchemaStore.nvim") },

  -- AI
  { src = gh("ColinKennedy/mega.logging") }, -- avante dependency
  { src = gh("ColinKennedy/mega.cmdparse") }, -- avante dependency
  { src = gh("yetone/avante.nvim") },
  { src = gh("Kaiser-Yang/blink-cmp-avante") },
  { src = gh("ThePrimeagen/99") },
}, { confirm = false })

require("craft.plugins.ui")
require("craft.plugins.editor")
require("craft.plugins.lsp")
require("craft.plugins.treesitter")
require("craft.plugins.ai")
