-- A hover-t a pyright adja, a ruff csak lint + formázás
---@type vim.lsp.Config
return {
  on_attach = function(client)
    client.server_capabilities.hoverProvider = false
  end,
}
