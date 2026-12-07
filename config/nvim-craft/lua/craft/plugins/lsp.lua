-- LSP: mason installs the servers and tools, native vim.lsp runs them.
-- Per-server settings: after/lsp/<server>.lua
local map = vim.keymap.set

-- Inside nvim, npm resolves to this config's bin/npm (npm 11, Node v24),
-- because npm 12 blocks packages served by the corporate (Zscaler) Artifactory.
vim.env.PATH = vim.fn.stdpath("config") .. "/bin:" .. vim.env.PATH

-- .NET: the user SDK lives in ~/.dotnet (the system dotnet is runtime-only)
local user_dotnet = vim.fn.expand("~/.dotnet")
if vim.fn.executable(user_dotnet .. "/dotnet") == 1 then
  vim.env.DOTNET_ROOT = user_dotnet
  vim.env.PATH = user_dotnet .. ":" .. user_dotnet .. "/tools:" .. vim.env.PATH
end

-- Is a .NET SDK available? (needed to install Roslyn and csharpier; a runtime is not enough)
local has_dotnet_sdk = vim.fn.executable("dotnet") == 1
  and vim.trim(vim.fn.system({ "dotnet", "--list-sdks" })) ~= ""

require("mason").setup()
require("mason-tool-installer").setup({
  ensure_installed = vim.tbl_filter(function(pkg)
    local needs_sdk = pkg == "roslyn-language-server" or pkg == "csharpier"
    return has_dotnet_sdk or not needs_sdk
  end, {
    -- to compile treesitter parsers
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

-- Every server gets blink.cmp's capabilities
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

-- C#: Roslyn (the server behind the VS Code C# extension)
require("roslyn").setup({})

-- Keymaps when an LSP attaches to a buffer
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
