-- Leader: space (must be set before plugins load)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Format on save (toggle: <leader>Uf global, <leader>UF buffer)
vim.g.autoformat = true

local opt = vim.opt

-- Line numbers
opt.number = true
opt.relativenumber = true
opt.cursorline = true -- only in the active window (see autocmds.lua)
opt.signcolumn = "yes"

-- Scrolling, wrapping
opt.wrap = false
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.smoothscroll = true

-- Indentation
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.shiftround = true

-- Search
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "nosplit"
opt.grepprg = "rg --vimgrep"
opt.grepformat = "%f:%l:%c:%m"

-- Appearance
opt.termguicolors = true
opt.showmode = false -- lualine shows it
opt.cmdheight = 0 -- floating cmdline (ui2 + tiny-cmdline)
opt.laststatus = 3 -- single global statusline
opt.winborder = "rounded" -- rounded floating windows
opt.pumheight = 10
opt.pumblend = 10
opt.list = true
opt.listchars = { tab = "» ", trail = "·", nbsp = "␣" }
opt.fillchars = {
  foldopen = vim.fn.nr2char(0xf47c),
  foldclose = vim.fn.nr2char(0xf460),
  fold = " ",
  foldsep = " ",
  diff = "╱",
  eob = " ",
}
-- showtabline: managed by craft.tabline (only with 2+ open files or vim tabs)

-- Windows
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen" -- recommended by edgy.nvim
opt.winminwidth = 5

-- Editing
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.mouse = "a"
opt.confirm = true
opt.virtualedit = "block"
opt.completeopt = "menu,menuone,noselect"
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.timeoutlen = 300 -- which-key shows up faster
opt.jumpoptions = "view"

-- Folding (treesitter)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldtext = ""

-- Floating cmdline and messages: nvim built-in ui2 (craftzdog's approach)
-- nvim 0.13: msg.msg.timeout and msg.cmd.height moved to 'messagesopt'
opt.messagesopt:append({ "timeout:5000", "maxheight:50" })
require("vim._core.ui2").enable({
  enable = true,
  msg = {
    targets = {
      [""] = "msg",
      empty = "cmd",
      bufwrite = "msg",
      confirm = "cmd",
      emsg = "pager",
      echo = "msg",
      echomsg = "msg",
      echoerr = "pager",
      completion = "cmd",
      list_cmd = "pager",
      lua_error = "pager",
      lua_print = "msg",
      progress = "pager",
      rpc_error = "pager",
      quickfix = "msg",
      search_cmd = "cmd",
      search_count = "cmd",
      shell_cmd = "pager",
      shell_err = "pager",
      shell_out = "pager",
      shell_ret = "msg",
      undo = "msg",
      verbose = "pager",
      wildlist = "cmd",
      wmsg = "msg",
      typed_cmd = "cmd",
    },
    dialog = { height = 0.5 },
    msg = { height = 0.3 },
    pager = { height = 0.5 },
  },
})
