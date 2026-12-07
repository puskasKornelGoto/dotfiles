-- Hover comes from pyright; ruff only lints and formats
---@type vim.lsp.Config
return {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
