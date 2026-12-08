local U = require("craft.util")
local map = vim.keymap.set

---------------------------------------------------------------------------
-- fzf-lua: file finder, grep and every other picker
---------------------------------------------------------------------------
local fzf = require("fzf-lua")
fzf.setup({
  "default-title",
  fzf_colors = true,
  fzf_opts = { ["--no-scrollbar"] = true },
  defaults = { formatter = "path.dirname_first" },
  winopts = {
    width = 0.8,
    height = 0.8,
    row = 0.5,
    col = 0.5,
    preview = { scrollchars = { "┃", " " } },
  },
  files = { cwd_prompt = false },
})
fzf.register_ui_select()

-- In the fzf window <c-j>/<c-k> move the selection (not the window-switch maps)
vim.api.nvim_create_autocmd("FileType", {
  pattern = "fzf",
  callback = function(ev)
    map("t", "<c-j>", "<c-j>", { buffer = ev.buf, nowait = true })
    map("t", "<c-k>", "<c-k>", { buffer = ev.buf, nowait = true })
  end,
})

-- stylua: ignore start
map("n", "<leader><space>", U.pick("files"), { desc = "Find Files (Root Dir)" })
map("n", "<leader>/", U.pick("live_grep"), { desc = "Grep (Root Dir)" })
map("n", "<leader>,", "<cmd>FzfLua buffers sort_mru=true sort_lastused=true<cr>", { desc = "Switch Buffer" })
map("n", "<leader>:", "<cmd>FzfLua command_history<cr>", { desc = "Command History" })
-- find
map("n", "<leader>fb", "<cmd>FzfLua buffers sort_mru=true sort_lastused=true<cr>", { desc = "Buffers" })
map("n", "<leader>fc", U.pick("files", { cwd = vim.fn.stdpath("config") }), { desc = "Find Config File" })
map("n", "<leader>ff", U.pick("files"), { desc = "Find Files (Root Dir)" })
map("n", "<leader>fF", U.pick("files", { root = false }), { desc = "Find Files (cwd)" })
map("n", "<leader>fg", "<cmd>FzfLua git_files<cr>", { desc = "Find Files (git-files)" })
map("n", "<leader>fr", "<cmd>FzfLua oldfiles<cr>", { desc = "Recent" })
map("n", "<leader>fR", U.pick("oldfiles", { root = false, cwd_only = true }), { desc = "Recent (cwd)" })
-- git
map("n", "<leader>gc", "<cmd>FzfLua git_commits<cr>", { desc = "Commits" })
map("n", "<leader>gd", "<cmd>FzfLua git_diff<cr>", { desc = "Git Diff (files)" })
map("n", "<leader>gs", "<cmd>FzfLua git_status<cr>", { desc = "Status" })
map("n", "<leader>gS", "<cmd>FzfLua git_stash<cr>", { desc = "Git Stash" })
-- search
map("n", '<leader>s"', "<cmd>FzfLua registers<cr>", { desc = "Registers" })
map("n", "<leader>sb", "<cmd>FzfLua lines<cr>", { desc = "Buffer Lines" })
map("n", "<leader>sc", "<cmd>FzfLua command_history<cr>", { desc = "Command History" })
map("n", "<leader>sC", "<cmd>FzfLua commands<cr>", { desc = "Commands" })
map("n", "<leader>sd", "<cmd>FzfLua diagnostics_workspace<cr>", { desc = "Diagnostics" })
map("n", "<leader>sD", "<cmd>FzfLua diagnostics_document<cr>", { desc = "Buffer Diagnostics" })
map("n", "<leader>sg", U.pick("live_grep"), { desc = "Grep (Root Dir)" })
map("n", "<leader>sG", U.pick("live_grep", { root = false }), { desc = "Grep (cwd)" })
map("n", "<leader>sh", "<cmd>FzfLua help_tags<cr>", { desc = "Help Pages" })
map("n", "<leader>sH", "<cmd>FzfLua highlights<cr>", { desc = "Search Highlight Groups" })
map("n", "<leader>sj", "<cmd>FzfLua jumps<cr>", { desc = "Jumplist" })
map("n", "<leader>sk", "<cmd>FzfLua keymaps<cr>", { desc = "Key Maps" })
map("n", "<leader>sm", "<cmd>FzfLua marks<cr>", { desc = "Jump to Mark" })
map("n", "<leader>sq", "<cmd>FzfLua quickfix<cr>", { desc = "Quickfix List" })
map("n", "<leader>sR", "<cmd>FzfLua resume<cr>", { desc = "Resume" })
map("n", "<leader>sw", U.pick("grep_cword"), { desc = "Word (Root Dir)" })
map("n", "<leader>sW", U.pick("grep_cword", { root = false }), { desc = "Word (cwd)" })
map("x", "<leader>sw", U.pick("grep_visual"), { desc = "Selection (Root Dir)" })
map("x", "<leader>sW", U.pick("grep_visual", { root = false }), { desc = "Selection (cwd)" })
map("n", "<leader>ss", "<cmd>FzfLua lsp_document_symbols<cr>", { desc = "Goto Symbol" })
map("n", "<leader>sS", "<cmd>FzfLua lsp_live_workspace_symbols<cr>", { desc = "Goto Symbol (Workspace)" })
map("n", "<leader>st", function() require("todo-comments.fzf").todo() end, { desc = "Todo" })
map("n", "<leader>UC", "<cmd>FzfLua colorschemes<cr>", { desc = "Colorscheme with Preview" })
-- stylua: ignore end

---------------------------------------------------------------------------
-- flash: s + letters -> jump
---------------------------------------------------------------------------
require("flash").setup()
-- stylua: ignore start
map({ "n", "x", "o" }, "s", function() require("flash").jump() end, { desc = "Flash" })
map({ "n", "x", "o" }, "S", function() require("flash").treesitter() end, { desc = "Flash Treesitter" })
map("o", "r", function() require("flash").remote() end, { desc = "Remote Flash" })
map({ "o", "x" }, "R", function() require("flash").treesitter_search() end, { desc = "Treesitter Search" })
map("c", "<c-s>", function() require("flash").toggle() end, { desc = "Toggle Flash Search" })
map({ "n", "x", "o" }, "<c-space>", function()
  require("flash").treesitter({ actions = { ["<c-space>"] = "next", ["<BS>"] = "prev" } })
end, { desc = "Treesitter Incremental Selection" })
-- stylua: ignore end

---------------------------------------------------------------------------
-- yanky: yank history ([y / ]y after a put, <leader>p list)
---------------------------------------------------------------------------
require("yanky").setup({
  system_clipboard = { sync_with_ring = not vim.env.SSH_CONNECTION },
  highlight = { timer = 150 },
})
-- stylua: ignore start
map({ "n", "x" }, "<leader>p", "<cmd>YankyRingHistory<cr>", { desc = "Open Yank History" })
map({ "n", "x" }, "y", "<Plug>(YankyYank)", { desc = "Yank Text" })
map({ "n", "x" }, "p", "<Plug>(YankyPutAfter)", { desc = "Put Text After Cursor" })
map({ "n", "x" }, "P", "<Plug>(YankyPutBefore)", { desc = "Put Text Before Cursor" })
map({ "n", "x" }, "gp", "<Plug>(YankyGPutAfter)", { desc = "Put Text After Selection" })
map({ "n", "x" }, "gP", "<Plug>(YankyGPutBefore)", { desc = "Put Text Before Selection" })
map("n", "[y", "<Plug>(YankyCycleForward)", { desc = "Cycle Forward Through Yank History" })
map("n", "]y", "<Plug>(YankyCycleBackward)", { desc = "Cycle Backward Through Yank History" })
map("n", "]p", "<Plug>(YankyPutIndentAfterLinewise)", { desc = "Put Indented After Cursor (Linewise)" })
map("n", "[p", "<Plug>(YankyPutIndentBeforeLinewise)", { desc = "Put Indented Before Cursor (Linewise)" })
map("n", ">p", "<Plug>(YankyPutIndentAfterShiftRight)", { desc = "Put and Indent Right" })
map("n", "<p", "<Plug>(YankyPutIndentAfterShiftLeft)", { desc = "Put and Indent Left" })
map("n", "=p", "<Plug>(YankyPutAfterFilter)", { desc = "Put After Applying a Filter" })
-- stylua: ignore end

---------------------------------------------------------------------------
-- Completion: blink.cmp (LSP, path, snippets, buffer, avante)
---------------------------------------------------------------------------
require("blink.cmp").setup({
  keymap = { preset = "enter", ["<C-y>"] = { "select_and_accept" } },
  completion = {
    accept = { auto_brackets = { enabled = true } },
    menu = { draw = { treesitter = { "lsp" } } },
    documentation = { auto_show = true, auto_show_delay_ms = 200 },
    ghost_text = { enabled = false },
  },
  sources = {
    default = { "lsp", "path", "snippets", "buffer", "avante" },
    providers = {
      avante = { module = "blink-cmp-avante", name = "Avante" },
    },
  },
  cmdline = {
    enabled = true,
    keymap = { preset = "cmdline", ["<Right>"] = false, ["<Left>"] = false },
    completion = {
      list = { selection = { preselect = false } },
      menu = {
        auto_show = function()
          return vim.fn.getcmdtype() == ":"
        end,
      },
      ghost_text = { enabled = true },
    },
  },
})

---------------------------------------------------------------------------
-- mini.pairs, mini.move (move lines/selection, see keymaps.lua)
---------------------------------------------------------------------------
require("mini.pairs").setup({
  modes = { insert = true, command = true, terminal = false },
})
require("mini.move").setup()

---------------------------------------------------------------------------
-- mini.ai: text objects (after v / y / d / c), e.g. vaf = whole function,
-- vif = function body. Tree-sitter based ones use nvim-treesitter-textobjects.
---------------------------------------------------------------------------
local ai = require("mini.ai")
ai.setup({
  n_lines = 500,
  custom_textobjects = {
    f = ai.gen_spec.treesitter({ a = "@function.outer", i = "@function.inner" }), -- function
    c = ai.gen_spec.treesitter({ a = "@class.outer", i = "@class.inner" }), -- class
    o = ai.gen_spec.treesitter({ -- code block: block / if / loop
      a = { "@block.outer", "@conditional.outer", "@loop.outer" },
      i = { "@block.inner", "@conditional.inner", "@loop.inner" },
    }),
    t = { "<([%p%w]-)%f[^<%w][^<>]->.-</%1>", "^<.->().*()</[^/]->$" }, -- html/jsx tag
    d = { "%f[%d]%d+" }, -- digits
    g = function() -- whole buffer
      local from = { line = 1, col = 1 }
      local to = { line = vim.fn.line("$"), col = math.max(vim.fn.getline("$"):len(), 1) }
      return { from = from, to = to }
    end,
    u = ai.gen_spec.function_call(), -- function call (u for "usage")
    U = ai.gen_spec.function_call({ name_pattern = "[%w_]" }), -- call without dot in name
  },
})

---------------------------------------------------------------------------
-- Git: mini.diff (signs + overlay), gitsigns (blame, hunk actions)
---------------------------------------------------------------------------
require("mini.diff").setup({
  view = {
    style = "sign",
    signs = { add = "▎", change = "▎", delete = "▁" },
  },
})
map("n", "<leader>go", function() require("mini.diff").toggle_overlay(0) end, { desc = "Toggle mini.diff overlay" })

local gs = require("gitsigns")
gs.setup({
  signcolumn = false, -- mini.diff draws the signs
  on_attach = function(buf)
    local function bmap(mode, l, r, desc)
      map(mode, l, r, { buffer = buf, desc = desc, silent = true })
    end
    -- stylua: ignore start
    bmap({ "n", "x" }, "<leader>ghs", ":Gitsigns stage_hunk<CR>", "Stage Hunk")
    bmap({ "n", "x" }, "<leader>ghr", ":Gitsigns reset_hunk<CR>", "Reset Hunk")
    bmap("n", "<leader>ghS", gs.stage_buffer, "Stage Buffer")
    bmap("n", "<leader>ghR", gs.reset_buffer, "Reset Buffer")
    bmap("n", "<leader>ghp", gs.preview_hunk_inline, "Preview Hunk Inline")
    bmap("n", "<leader>ghb", function() gs.blame_line({ full = true }) end, "Blame Line")
    bmap("n", "<leader>gb", function() gs.blame_line({ full = true }) end, "Blame Line")
    bmap("n", "<leader>ghB", function() gs.blame() end, "Blame Buffer")
    bmap("n", "<leader>ghd", gs.diffthis, "Diff This")
    -- stylua: ignore end
  end,
})

---------------------------------------------------------------------------
-- Formatting: conform, automatically on save
---------------------------------------------------------------------------
local web = { "prettierd", "prettier", stop_after_first = true }
require("conform").setup({
  default_format_opts = { timeout_ms = 3000, lsp_format = "fallback" },
  formatters_by_ft = {
    lua = { "stylua" },
    go = { "goimports", "gofumpt" },
    python = { "ruff_organize_imports", "ruff_format" },
    rust = { "rustfmt" },
    cs = { "csharpier" },
    sql = { "sql_formatter" },
    elm = { "elm_format" },
    toml = { "taplo" },
    sh = { "shfmt" },
    javascript = web,
    javascriptreact = web,
    typescript = web,
    typescriptreact = web,
    json = web,
    jsonc = web,
    yaml = web,
    markdown = web,
    html = web,
    css = web,
    scss = web,
  },
  format_on_save = function(buf)
    local enabled = vim.b[buf].autoformat
    if enabled == nil then
      enabled = vim.g.autoformat
    end
    if not enabled then
      return
    end
    return { timeout_ms = 1000, lsp_format = "fallback" }
  end,
})
map({ "n", "x" }, "<leader>cf", function() require("conform").format() end, { desc = "Format" })
vim.o.formatexpr = "v:lua.require'conform'.formatexpr()"

---------------------------------------------------------------------------
-- Treesitter context: keep the enclosing function header at the top
---------------------------------------------------------------------------
require("treesitter-context").setup({ mode = "cursor", max_lines = 3 })
map("n", "<leader>Ut", function() require("treesitter-context").toggle() end, { desc = "Toggle Treesitter Context" })
