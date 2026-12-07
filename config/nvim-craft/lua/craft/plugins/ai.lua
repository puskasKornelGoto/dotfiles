local map = vim.keymap.set

---------------------------------------------------------------------------
-- avante.nvim (ugyanazokkal a beállításokkal, mint a LazyVim extrában)
---------------------------------------------------------------------------
local ok, avante = pcall(require, "avante")
if ok then
  avante.setup({
    provider = "copilot",
    selection = { hint_display = "none" },
    behaviour = { auto_set_keymaps = false },
  })
else
  vim.notify("avante.nvim még nem töltött be (első indításkor a build még futhat)", vim.log.levels.WARN)
end

-- stylua: ignore start
map("n", "<leader>aa", "<cmd>AvanteAsk<cr>", { desc = "Ask Avante" })
map("n", "<leader>ac", "<cmd>AvanteChat<cr>", { desc = "Chat with Avante" })
map("n", "<leader>ae", "<cmd>AvanteEdit<cr>", { desc = "Edit Avante" })
map("n", "<leader>af", "<cmd>AvanteFocus<cr>", { desc = "Focus Avante" })
map("n", "<leader>ah", "<cmd>AvanteHistory<cr>", { desc = "Avante History" })
map("n", "<leader>am", "<cmd>AvanteModels<cr>", { desc = "Select Avante Model" })
map("n", "<leader>an", "<cmd>AvanteChatNew<cr>", { desc = "New Avante Chat" })
map("n", "<leader>ap", "<cmd>AvanteSwitchProvider<cr>", { desc = "Switch Avante Provider" })
map("n", "<leader>ar", "<cmd>AvanteRefresh<cr>", { desc = "Refresh Avante" })
map("n", "<leader>as", "<cmd>AvanteStop<cr>", { desc = "Stop Avante" })
map("n", "<leader>at", "<cmd>AvanteToggle<cr>", { desc = "Toggle Avante" })
-- stylua: ignore end

---------------------------------------------------------------------------
-- 99 (ThePrimeagen) — ugyanaz a beállítás, mint a régi configodban
---------------------------------------------------------------------------
local _99 = require("99")
local basename = vim.fs.basename(vim.uv.cwd() or "nvim")

_99.setup({
  logger = {
    level = _99.DEBUG,
    path = "/tmp/" .. basename .. ".99.debug",
    print_on_error = true,
  },
  completion = { source = "native" },
  md_files = { "AGENT.md" },
})

-- stylua: ignore start
map("n", "<leader>9s", function() _99.search() end, { desc = "99: Search" })
map("v", "<leader>9v", function() _99.visual() end, { desc = "99: Visual replace" })
map("n", "<leader>9x", function() _99.stop_all_requests() end, { desc = "99: Stop all requests" })
map("n", "<leader>9o", function() _99.open() end, { desc = "99: Open last results" })
map("n", "<leader>9l", function() _99.view_logs() end, { desc = "99: View logs" })
map("n", "<leader>9m", function() require("99.extensions.fzf_lua").select_model() end, { desc = "99: Select model" })
map("n", "<leader>9p", function() require("99.extensions.fzf_lua").select_provider() end, { desc = "99: Select provider" })
-- stylua: ignore end
