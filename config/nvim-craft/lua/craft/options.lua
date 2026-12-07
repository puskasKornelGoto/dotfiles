-- Leader: space (a pluginok előtt kell beállítani)
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Formázás mentéskor (kapcsoló: <leader>uf globális, <leader>uF buffer)
vim.g.autoformat = true

local opt = vim.opt

-- Sorszámok
opt.number = true
opt.relativenumber = true
opt.cursorline = true -- csak az aktív ablakban (lásd autocmds.lua)
opt.signcolumn = "yes"

-- Görgetés, tördelés
opt.wrap = false
opt.scrolloff = 10
opt.sidescrolloff = 8
opt.smoothscroll = true

-- Behúzás
opt.expandtab = true
opt.shiftwidth = 2
opt.tabstop = 2
opt.softtabstop = 2
opt.smartindent = true
opt.shiftround = true

-- Keresés
opt.ignorecase = true
opt.smartcase = true
opt.inccommand = "nosplit"
opt.grepprg = "rg --vimgrep"
opt.grepformat = "%f:%l:%c:%m"

-- Megjelenés
opt.termguicolors = true
opt.showmode = false -- a lualine mutatja
opt.cmdheight = 0 -- lebegő cmdline (ui2 + tiny-cmdline)
opt.laststatus = 3 -- egyetlen, globális statusline
opt.winborder = "rounded" -- lekerekített lebegő ablakok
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
-- showtabline: a craft.tabline állítja (csak ha 2+ fájl vagy vim tab van nyitva)

-- Ablakok
opt.splitbelow = true
opt.splitright = true
opt.splitkeep = "screen" -- edgy.nvim ajánlás
opt.winminwidth = 5

-- Szerkesztés
opt.clipboard = vim.env.SSH_CONNECTION and "" or "unnamedplus"
opt.mouse = "a"
opt.confirm = true
opt.virtualedit = "block"
opt.completeopt = "menu,menuone,noselect"
opt.undofile = true
opt.undolevels = 10000
opt.updatetime = 200
opt.timeoutlen = 300 -- which-key gyorsabban jelenik meg
opt.jumpoptions = "view"

-- Folding (treesitter)
opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldlevel = 99
opt.foldtext = ""

-- Lebegő cmdline és üzenetek: az nvim 0.12 beépített ui2-je (craftzdog megoldása)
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
    cmd = { height = 0.5 },
    dialog = { height = 0.5 },
    msg = { height = 0.3, timeout = 5000 },
    pager = { height = 0.5 },
  },
})
