local U = require("craft.util")
local icons = U.icons
local map = vim.keymap.set

---------------------------------------------------------------------------
-- Téma: Kanso Vivid, átlátszó háttérrel (hangolás: :KansoVivid)
---------------------------------------------------------------------------
require("craft.kanso-vivid").load()

-- Ikonok (nvim-web-devicons helyett, a neo-tree is ezt kapja)
require("mini.icons").setup()
require("mini.icons").mock_nvim_web_devicons()

-- Tabline (csak ha több vim tab van)
require("craft.tabline").setup()

---------------------------------------------------------------------------
-- Snacks: értesítések, indent vonalak, lazygit, buffer törlés, ...
---------------------------------------------------------------------------
require("snacks").setup({
  bigfile = { enabled = true },
  quickfile = { enabled = true },
  indent = { enabled = true },
  scope = { enabled = true },
  input = { enabled = true },
  notifier = { enabled = true },
  statuscolumn = { enabled = true },
  words = { enabled = true },
  -- Smooth scrolling: <C-d>/<C-u>, <C-f>/<C-b>, gg/G, zz, keresés, egérgörgő...
  scroll = {
    enabled = true,
    animate = {
      duration = { step = 15, total = 250 }, -- egy görgetés max. 250 ms
      easing = "linear",
    },
  },
  picker = { enabled = false }, -- az fzf-lua a picker
  lazygit = { enabled = true, configure = true },
})

map("n", "<leader>gg", function() Snacks.lazygit({ cwd = U.root() }) end, { desc = "Lazygit (Root Dir)" })
map("n", "<leader>gG", function() Snacks.lazygit() end, { desc = "Lazygit (cwd)" })
map("n", "<leader>gf", function() Snacks.lazygit.log_file() end, { desc = "Lazygit Current File History" })
map("n", "<leader>gl", function() Snacks.lazygit.log({ cwd = U.root() }) end, { desc = "Lazygit Log" })
map({ "n", "x" }, "<leader>gB", function() Snacks.gitbrowse() end, { desc = "Git Browse (open)" })
map("n", "<leader>bd", function() Snacks.bufdelete() end, { desc = "Delete Buffer" })
map("n", "<leader>bo", function() Snacks.bufdelete.other() end, { desc = "Delete Other Buffers" })
map("n", "<leader>n", function() Snacks.notifier.show_history() end, { desc = "Notification History" })
map("n", "<leader>Un", function() Snacks.notifier.hide() end, { desc = "Dismiss All Notifications" })
map("n", "<leader>cR", function() Snacks.rename.rename_file() end, { desc = "Rename File" })
map({ "n", "t" }, "]]", function() Snacks.words.jump(vim.v.count1) end, { desc = "Next Reference" })
map({ "n", "t" }, "[[", function() Snacks.words.jump(-vim.v.count1) end, { desc = "Prev Reference" })

---------------------------------------------------------------------------
-- Lebegő cmdline (craftzdog: ui2 az options.lua-ban + tiny-cmdline)
---------------------------------------------------------------------------
require("tiny-cmdline").setup({
  position = { y = "20%" },
  -- a / és ? keresés is a keretes lebegő ablakban jelenjen meg (alapból alul lenne)
  native_types = {},
  -- a keret tetején felirat: "Cmdline" / "Search" stb.
  title = { enabled = true, pos = "center" },
  -- a blink.cmp kiegészítő menü kövesse az áthelyezett ablakot
  on_reposition = require("tiny-cmdline").adapters.blink,
})

---------------------------------------------------------------------------
-- Alsó sáv: lualine, a LazyVim elrendezésével (mode | branch | ... | óra)
---------------------------------------------------------------------------
require("lualine").setup({
  options = {
    theme = "auto",
    globalstatus = true,
    disabled_filetypes = { statusline = { "snacks_dashboard" } },
  },
  sections = {
    lualine_a = { "mode" },
    lualine_b = { "branch" },
    lualine_c = {
      U.lualine_root_dir(),
      {
        "diagnostics",
        symbols = {
          error = icons.diagnostics.Error,
          warn = icons.diagnostics.Warn,
          info = icons.diagnostics.Info,
          hint = icons.diagnostics.Hint,
        },
      },
      { "filetype", icon_only = true, separator = "", padding = { left = 1, right = 0 } },
      { U.lualine_pretty_path() },
    },
    lualine_x = {
      {
        function()
          return "󰑋 " .. vim.fn.reg_recording()
        end,
        cond = function()
          return vim.fn.reg_recording() ~= ""
        end,
        color = function()
          return { fg = Snacks.util.color("DiagnosticError") }
        end,
      },
      {
        "diff",
        symbols = { added = icons.git.added, modified = icons.git.modified, removed = icons.git.removed },
        source = function()
          local s = vim.b.minidiff_summary
          if s then
            return { added = s.add, modified = s.change, removed = s.delete }
          end
        end,
      },
    },
    lualine_y = {
      { "progress", separator = " ", padding = { left = 1, right = 0 } },
      { "location", padding = { left = 0, right = 1 } },
    },
    lualine_z = {
      function()
        return icons.clock .. " " .. os.date("%R")
      end,
    },
  },
  extensions = { "neo-tree", "fzf" },
})

---------------------------------------------------------------------------
-- which-key: a space után felugró menü
---------------------------------------------------------------------------
require("which-key").setup({
  preset = "helix",
  spec = {
    {
      mode = { "n", "x" },
      { "<leader><tab>", group = "tabs" },
      { "<leader>9", group = "99 (AI)" },
      { "<leader>a", group = "ai (avante)" },
      { "<leader>b", group = "buffer" },
      { "<leader>c", group = "code" },
      { "<leader>f", group = "file/find" },
      { "<leader>g", group = "git" },
      { "<leader>gh", group = "hunks" },
      { "<leader>q", group = "quit" },
      { "<leader>s", group = "search" },
      { "<leader>U", group = "ui (kapcsolók)" },
      { "<leader>w", group = "windows", proxy = "<c-w>" },
      { "<leader>y", group = "yank/copy" },
      { "[", group = "prev" },
      { "]", group = "next" },
      { "g", group = "goto" },
      { "z", group = "fold" },
    },
  },
})
map("n", "<leader>?", function() require("which-key").show({ global = false }) end, { desc = "Buffer Keymaps (which-key)" })

---------------------------------------------------------------------------
-- Animált kurzor
---------------------------------------------------------------------------
require("smear_cursor").setup({
  hide_target_hack = true,
  cursor_color = "none",
})

---------------------------------------------------------------------------
-- Neo-tree + edgy: bal oldali sáv Filesystem / Buffers / Git status részekkel
---------------------------------------------------------------------------
require("neo-tree").setup({
  sources = { "filesystem", "buffers", "git_status" },
  open_files_do_not_replace_types = { "terminal", "Trouble", "trouble", "qf", "Outline", "edgy" },
  filesystem = {
    bind_to_cwd = false,
    follow_current_file = { enabled = true },
    use_libuv_file_watcher = true,
  },
  window = {
    mappings = {
      ["l"] = "open",
      ["h"] = "close_node",
      ["<space>"] = "none",
      ["Y"] = {
        function(state)
          vim.fn.setreg("+", state.tree:get_node():get_id(), "c")
        end,
        desc = "Copy Path to Clipboard",
      },
      ["O"] = {
        function(state)
          vim.ui.open(state.tree:get_node().path)
        end,
        desc = "Open with System Application",
      },
      ["P"] = { "toggle_preview", config = { use_float = false } },
    },
  },
  default_component_configs = {
    indent = {
      with_expanders = true,
      expander_collapsed = icons.fold_closed,
      expander_expanded = icons.fold_open,
      expander_highlight = "NeoTreeExpander",
    },
    git_status = {
      symbols = { unstaged = "󰄱", staged = "󰱒" },
    },
  },
  event_handlers = {
    {
      event = "file_moved",
      handler = function(data)
        Snacks.rename.on_rename_file(data.source, data.destination)
      end,
    },
    {
      event = "file_renamed",
      handler = function(data)
        Snacks.rename.on_rename_file(data.source, data.destination)
      end,
    },
  },
})

local function neotree(opts)
  return function()
    require("neo-tree.command").execute(opts())
  end
end
map("n", "<leader>fe", neotree(function() return { toggle = true, dir = U.root() } end), { desc = "Explorer NeoTree (Root Dir)" })
map("n", "<leader>fE", neotree(function() return { toggle = true, dir = U.cwd() } end), { desc = "Explorer NeoTree (cwd)" })
map("n", "<leader>e", "<leader>fe", { desc = "Explorer NeoTree (Root Dir)", remap = true })
map("n", "<leader>E", "<leader>fE", { desc = "Explorer NeoTree (cwd)", remap = true })
map("n", "<leader>ge", neotree(function() return { source = "git_status", toggle = true } end), { desc = "Git Explorer" })
map("n", "<leader>be", neotree(function() return { source = "buffers", toggle = true } end), { desc = "Buffer Explorer" })

-- Ha mappát nyitsz meg (nvim .), a neo-tree mutassa
if vim.fn.argc(-1) == 1 then
  local stat = vim.uv.fs_stat(vim.fn.argv(0) --[[@as string]])
  if stat and stat.type == "directory" then
    vim.schedule(function()
      require("neo-tree.command").execute({ action = "show", dir = vim.fn.argv(0) })
    end)
  end
end

local edgy_left = {}
local positions = { filesystem = "left", buffers = "top", git_status = "right" }
for _, source in ipairs({ "filesystem", "buffers", "git_status" }) do
  table.insert(edgy_left, {
    title = "Neo-Tree " .. source:gsub("_", " "):gsub("^%l", string.upper),
    ft = "neo-tree",
    filter = function(buf)
      return vim.b[buf].neo_tree_source == source
    end,
    pinned = true,
    open = function()
      vim.cmd(("Neotree show position=%s %s dir=%s"):format(positions[source], source, U.root()))
    end,
  })
end

require("edgy").setup({
  left = edgy_left,
  bottom = {
    { ft = "qf", title = "QuickFix" },
    {
      ft = "help",
      size = { height = 20 },
      filter = function(buf)
        return vim.bo[buf].buftype == "help"
      end,
    },
  },
  keys = {
    ["<c-Right>"] = function(win) win:resize("width", 2) end,
    ["<c-Left>"] = function(win) win:resize("width", -2) end,
    ["<c-Up>"] = function(win) win:resize("height", 2) end,
    ["<c-Down>"] = function(win) win:resize("height", -2) end,
  },
})
map("n", "<leader>Ue", function() require("edgy").toggle() end, { desc = "Edgy Toggle" })

-- Neo-tree frissítése lazygit bezárása után
vim.api.nvim_create_autocmd("TermClose", {
  pattern = "*lazygit",
  callback = function()
    if package.loaded["neo-tree.sources.git_status"] then
      require("neo-tree.sources.git_status").refresh()
    end
  end,
})

---------------------------------------------------------------------------
-- TODO kommentek, Markdown megjelenítés
---------------------------------------------------------------------------
require("todo-comments").setup()
map("n", "]t", function() require("todo-comments").jump_next() end, { desc = "Next Todo Comment" })
map("n", "[t", function() require("todo-comments").jump_prev() end, { desc = "Previous Todo Comment" })

require("render-markdown").setup({
  file_types = { "markdown", "Avante" },
})

---------------------------------------------------------------------------
-- Diagnosztika megjelenése
---------------------------------------------------------------------------
vim.diagnostic.config({
  underline = true,
  update_in_insert = false,
  severity_sort = true,
  virtual_text = { spacing = 4, source = "if_many", prefix = "●" },
  float = { border = "rounded", source = "if_many" },
  signs = {
    text = {
      [vim.diagnostic.severity.ERROR] = icons.diagnostics.Error,
      [vim.diagnostic.severity.WARN] = icons.diagnostics.Warn,
      [vim.diagnostic.severity.HINT] = icons.diagnostics.Hint,
      [vim.diagnostic.severity.INFO] = icons.diagnostics.Info,
    },
  },
})
