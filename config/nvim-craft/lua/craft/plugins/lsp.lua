-- LSP: mason telepíti a szervereket és eszközöket, a natív vim.lsp kezeli őket.
-- Szerverenkénti beállítások: after/lsp/<szerver>.lua
local map = vim.keymap.set

-- Az nvimen belül az npm a config saját bin/npm-jét használja (npm 11, Node v24),
-- mert az npm 12 letiltja a céges (Zscaler) Artifactory csomagjait.
vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH

-- .NET: a felhasználói SDK a ~/.dotnet mappában van (a rendszer dotnet-je csak runtime)
local user_dotnet = vim.fn.expand("~/.dotnet")
if vim.fn.executable(user_dotnet .. "/dotnet") == 1 then
  vim.env.DOTNET_ROOT = user_dotnet
  vim.env.PATH = user_dotnet .. ":" .. user_dotnet .. "/tools:" .. vim.env.PATH
end

-- Van-e .NET SDK? (a Roslyn és a csharpier telepítéséhez kell; a runtime nem elég)
local has_dotnet_sdk = vim.fn.executable("dotnet") == 1
  and vim.trim(vim.fn.system({ "dotnet", "--list-sdks" })) ~= ""

require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = vim.tbl_filter(function(pkg)
    local needs_sdk = pkg == "roslyn-language-server" or pkg == "csharpier"
    return has_dotnet_sdk or not needs_sdk
  end, {
    -- treesitter parserek fordításához
    "tree-sitter-cli",
    -- Rust
    "rust-analyzer",
    -- Go
    "gopls",
    "goimports",
    "gofumpt",
    -- Python
    "pyright",
    "ruff",
    -- TS / JS
    "vtsls",
    "eslint-lsp",
    "prettierd",
    "prettier",
    -- C#
    "roslyn-language-server",
    "csharpier",
    -- SQL
    "sql-formatter",
    -- HTML / CSS
    "html-lsp",
    "css-lsp",
    -- Elm
    "elm-language-server",
    "elm-format",
    -- JSON / YAML / Markdown / TOML / Docker / Lua / Shell
    "json-lsp",
    "yaml-language-server",
    "marksman",
    "taplo",
    "dockerfile-language-server",
    "lua-language-server",
    "stylua",
    "shfmt",
  }),
  auto_update = false,
  run_on_start = true,
})

-- Minden szerver megkapja a blink.cmp képességeit
vim.lsp.config("*", {
  capabilities = require("blink.cmp").get_lsp_capabilities({
    workspace = { fileOperations = { didRename = true, willRename = true } },
  }),
})

vim.lsp.enable({
  "rust_analyzer",
  "gopls",
  "pyright",
  "ruff",
  "vtsls",
  "eslint",
  "html",
  "cssls",
  "elmls",
  "jsonls",
  "yamlls",
  "marksman",
  "taplo",
  "dockerls",
  "lua_ls",
})

-- C#: Roslyn (a VS Code C# kiegészítő szervere)
require("roslyn").setup({})

-- Billentyűk, amikor egy LSP csatlakozik a bufferhez
vim.api.nvim_create_autocmd("LspAttach", {
  group = vim.api.nvim_create_augroup("craft_lsp_attach", { clear = true }),
  callback = function(ev)
    local function bmap(mode, lhs, rhs, desc, extra)
      map(mode, lhs, rhs, vim.tbl_extend("force", { buffer = ev.buf, desc = desc, silent = true }, extra or {}))
    end
    -- stylua: ignore start
    bmap("n", "gd", "<cmd>FzfLua lsp_definitions jump1=true ignore_current_line=true<cr>", "Goto Definition")
    bmap("n", "gr", "<cmd>FzfLua lsp_references jump1=true ignore_current_line=true<cr>", "References", { nowait = true })
    bmap("n", "gI", "<cmd>FzfLua lsp_implementations jump1=true ignore_current_line=true<cr>", "Goto Implementation")
    bmap("n", "gy", "<cmd>FzfLua lsp_typedefs jump1=true ignore_current_line=true<cr>", "Goto T[y]pe Definition")
    bmap("n", "gD", vim.lsp.buf.declaration, "Goto Declaration")
    bmap("n", "K", function() vim.lsp.buf.hover() end, "Hover")
    bmap("n", "gK", function() vim.lsp.buf.signature_help() end, "Signature Help")
    bmap("i", "<c-k>", function() vim.lsp.buf.signature_help() end, "Signature Help")
    bmap({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code Action")
    bmap("n", "<leader>cr", vim.lsp.buf.rename, "Rename")
    bmap("n", "<leader>cl", "<cmd>checkhealth vim.lsp<cr>", "LSP Info")
    -- stylua: ignore end
  end,
})
