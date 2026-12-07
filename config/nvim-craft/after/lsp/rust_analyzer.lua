---@type vim.lsp.Config
return {
  settings = {
    ["rust-analyzer"] = {
      cargo = { allFeatures = true, loadOutDirsFromCheck = true },
      checkOnSave = true,
      check = { command = "clippy" },
      procMacro = { enable = true },
    },
  },
}
