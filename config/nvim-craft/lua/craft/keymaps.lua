-- Általános billentyűk (a pluginok billentyűi a plugins/*.lua fájlokban vannak)
local map = vim.keymap.set
local U = require("craft.util")

-- Jobb fel/le mozgás tördelt sorokon
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Ablakok közti mozgás
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })

-- Ablakok átméretezése
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- Sorok mozgatása (mini.move): normál módban az aktuális sor, visual módban a
-- kijelölés (V: több teljes sor, v / Ctrl+v: kijelölt szöveg / blokk).
-- Ctrl+Shift+j/k: le/fel, Ctrl+Shift+h/l: behúzás balra/jobbra. Számmal is megy: 3<C-S-j>
-- (Alt+h/j/k/l ugyanezt csinálja, ha a terminál az Option-t Alt-ként küldi.)
for key, dir in pairs({ j = "down", k = "up", h = "left", l = "right" }) do
  local d = ({ down = "Down", up = "Up", left = "Left", right = "Right" })[dir]
  map("n", "<S-C-" .. key .. ">", function() require("mini.move").move_line(dir) end, { desc = "Move Line " .. d })
  map("x", "<S-C-" .. key .. ">", function() require("mini.move").move_selection(dir) end, { desc = "Move Selection " .. d })
end

-- Bufferek
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })

-- Keresés: n mindig előre, N mindig hátra (akkor is, ha ?-lel vagy #-mel kerestél).
-- A találat mindig a képernyő közepére kerül (zz); a 'zv' kinyitja a foldot,
-- ha a találat egy összecsukott részben van.
map("n", "n", "'Nn'[v:searchforward].'zvzz'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward].'zz'", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zvzz'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward].'zz'", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
-- a szó alatti kurzorra keresés is középre ugrik
map("n", "*", "*zvzz", { desc = "Search Word Forward" })
map("n", "#", "#zvzz", { desc = "Search Word Backward" })
map("n", "g*", "g*zvzz", { desc = "Search Partial Word Forward" })
map("n", "g#", "g#zvzz", { desc = "Search Partial Word Backward" })
-- /-lel vagy ?-lel indított keresés: Enter után is középre ugrik
map("c", "<CR>", function()
  local t = vim.fn.getcmdtype()
  return (t == "/" or t == "?") and "<CR>zvzz" or "<CR>"
end, { expr = true, desc = "Execute (search: center result)" })

-- Keresés kiemelésének törlése Esc-re
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("noh")
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })

-- Mentés
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- Behúzás visual módban, a kijelölés megmarad
map("x", "<", "<gv")
map("x", ">", ">gv")

-- x nem írja felül a vágólapot (craftzdog)
map("n", "x", '"_x')

-- Új fájl, kilépés
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })

-- Splitek
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })

-- Vim tabok
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })

-- Diagnosztika
local function diag_jump(count, severity)
  return function()
    vim.diagnostic.jump({ count = count, float = true, severity = severity and vim.diagnostic.severity[severity] })
  end
end
map("n", "<leader>cd", vim.diagnostic.open_float, { desc = "Line Diagnostics" })
map("n", "]e", diag_jump(1, "ERROR"), { desc = "Next Error" })
map("n", "[e", diag_jump(-1, "ERROR"), { desc = "Prev Error" })
map("n", "]w", diag_jump(1, "WARN"), { desc = "Next Warning" })
map("n", "[w", diag_jump(-1, "WARN"), { desc = "Prev Warning" })

-- Útvonal másolása (craftzdog)
map("n", "<leader>yf", function() U.yank_path_with_line(false) end, { desc = "Yank Relative Path:Line" })
map("n", "<leader>yp", function() U.yank_path_with_line(true) end, { desc = "Yank Absolute Path:Line" })
map("x", "<leader>yc", ":<C-u>lua require('craft.util').copy_as_codeblock()<cr>", { desc = "Copy as Code Block", silent = true })

-- Formázás mentéskor ki/be
map("n", "<leader>Uf", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.b.autoformat = nil
  vim.notify("Formázás mentéskor (globális): " .. (vim.g.autoformat and "BE" or "KI"))
end, { desc = "Toggle Auto Format (Global)" })
map("n", "<leader>UF", function()
  local cur = vim.b.autoformat
  if cur == nil then
    cur = vim.g.autoformat
  end
  vim.b.autoformat = not cur
  vim.notify("Formázás mentéskor (buffer): " .. (vim.b.autoformat and "BE" or "KI"))
end, { desc = "Toggle Auto Format (Buffer)" })

-- Inlay hintek ki/be
map("n", "<leader>Uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Toggle Inlay Hints" })

-- Frissítés: pluginok + mason eszközök
-- A vim.pack.update() megnyit egy áttekintő buffert a változásokkal:
--   :w  -> frissítések alkalmazása,  :q -> mégse
-- (a treesitter parserek a nvim-treesitter frissülésekor maguktól frissülnek)
map("n", "<leader>u", function()
  vim.notify("Frissítés: pluginok (vim.pack) és mason eszközök…")
  vim.cmd("MasonToolsUpdate")
  vim.pack.update()
end, { desc = "Update (plugins + mason)" })
