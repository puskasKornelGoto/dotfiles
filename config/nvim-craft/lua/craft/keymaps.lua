-- General keymaps (plugin keymaps live in plugins/*.lua)
local map = vim.keymap.set
local U = require("craft.util")

-- Better up/down on wrapped lines
map({ "n", "x" }, "j", "v:count == 0 ? 'gj' : 'j'", { expr = true, silent = true })
map({ "n", "x" }, "k", "v:count == 0 ? 'gk' : 'k'", { expr = true, silent = true })

-- Move between windows
map("n", "<C-h>", "<C-w>h", { desc = "Go to Left Window", remap = true })
map("n", "<C-j>", "<C-w>j", { desc = "Go to Lower Window", remap = true })
map("n", "<C-k>", "<C-w>k", { desc = "Go to Upper Window", remap = true })
map("n", "<C-l>", "<C-w>l", { desc = "Go to Right Window", remap = true })

-- Resize windows
map("n", "<C-Up>", "<cmd>resize +2<cr>", { desc = "Increase Window Height" })
map("n", "<C-Down>", "<cmd>resize -2<cr>", { desc = "Decrease Window Height" })
map("n", "<C-Left>", "<cmd>vertical resize -2<cr>", { desc = "Decrease Window Width" })
map("n", "<C-Right>", "<cmd>vertical resize +2<cr>", { desc = "Increase Window Width" })

-- Move lines (mini.move): the current line in normal mode, the selection in
-- visual mode (V: whole lines, v / Ctrl+v: selected text / block).
-- Ctrl+Shift+j/k: down/up, Ctrl+Shift+h/l: indent left/right. Counts work: 3<C-S-j>
-- (Alt+h/j/k/l does the same if the terminal sends Option as Alt.)
for key, dir in pairs({ j = "down", k = "up", h = "left", l = "right" }) do
  local d = ({ down = "Down", up = "Up", left = "Left", right = "Right" })[dir]
  map("n", "<S-C-" .. key .. ">", function() require("mini.move").move_line(dir) end, { desc = "Move Line " .. d })
  map("x", "<S-C-" .. key .. ">", function() require("mini.move").move_selection(dir) end, { desc = "Move Selection " .. d })
end

-- Buffers
map("n", "<S-h>", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "<S-l>", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "[b", "<cmd>bprevious<cr>", { desc = "Prev Buffer" })
map("n", "]b", "<cmd>bnext<cr>", { desc = "Next Buffer" })
map("n", "<leader>bb", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })
map("n", "<leader>`", "<cmd>e #<cr>", { desc = "Switch to Other Buffer" })

-- Search: n always goes forward, N always backward (even after ? or #).
-- The match is always centered on screen (zz); 'zv' opens the fold
-- if the match is inside a closed fold.
map("n", "n", "'Nn'[v:searchforward].'zvzz'", { expr = true, desc = "Next Search Result" })
map("x", "n", "'Nn'[v:searchforward].'zz'", { expr = true, desc = "Next Search Result" })
map("o", "n", "'Nn'[v:searchforward]", { expr = true, desc = "Next Search Result" })
map("n", "N", "'nN'[v:searchforward].'zvzz'", { expr = true, desc = "Prev Search Result" })
map("x", "N", "'nN'[v:searchforward].'zz'", { expr = true, desc = "Prev Search Result" })
map("o", "N", "'nN'[v:searchforward]", { expr = true, desc = "Prev Search Result" })
-- searching the word under the cursor centers too
map("n", "*", "*zvzz", { desc = "Search Word Forward" })
map("n", "#", "#zvzz", { desc = "Search Word Backward" })
map("n", "g*", "g*zvzz", { desc = "Search Partial Word Forward" })
map("n", "g#", "g#zvzz", { desc = "Search Partial Word Backward" })
-- searches started with / or ?: center after Enter as well
map("c", "<CR>", function()
  local t = vim.fn.getcmdtype()
  return (t == "/" or t == "?") and "<CR>zvzz" or "<CR>"
end, { expr = true, desc = "Execute (search: center result)" })

-- Clear search highlight on Esc
map({ "i", "n", "s" }, "<esc>", function()
  vim.cmd("noh")
  return "<esc>"
end, { expr = true, desc = "Escape and Clear hlsearch" })

-- Save
map({ "i", "x", "n", "s" }, "<C-s>", "<cmd>w<cr><esc>", { desc = "Save File" })

-- Indent in visual mode, keep the selection
map("x", "<", "<gv")
map("x", ">", ">gv")

-- x does not overwrite the clipboard (craftzdog)
map("n", "x", '"_x')

-- New file, quit
map("n", "<leader>fn", "<cmd>enew<cr>", { desc = "New File" })
map("n", "<leader>qq", "<cmd>qa<cr>", { desc = "Quit All" })

-- Splits
map("n", "<leader>-", "<C-W>s", { desc = "Split Window Below", remap = true })
map("n", "<leader>|", "<C-W>v", { desc = "Split Window Right", remap = true })
map("n", "<leader>wd", "<C-W>c", { desc = "Delete Window", remap = true })

-- Vim tabs
map("n", "<leader><tab><tab>", "<cmd>tabnew<cr>", { desc = "New Tab" })
map("n", "<leader><tab>]", "<cmd>tabnext<cr>", { desc = "Next Tab" })
map("n", "<leader><tab>[", "<cmd>tabprevious<cr>", { desc = "Previous Tab" })
map("n", "<leader><tab>d", "<cmd>tabclose<cr>", { desc = "Close Tab" })
map("n", "<leader><tab>o", "<cmd>tabonly<cr>", { desc = "Close Other Tabs" })

-- Diagnostics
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

-- Copy path (craftzdog)
map("n", "<leader>yf", function() U.yank_path_with_line(false) end, { desc = "Yank Relative Path:Line" })
map("n", "<leader>yp", function() U.yank_path_with_line(true) end, { desc = "Yank Absolute Path:Line" })
map("x", "<leader>yc", ":<C-u>lua require('craft.util').copy_as_codeblock()<cr>", { desc = "Copy as Code Block", silent = true })

-- Toggle format on save
map("n", "<leader>Uf", function()
  vim.g.autoformat = not vim.g.autoformat
  vim.b.autoformat = nil
  vim.notify("Format on save (global): " .. (vim.g.autoformat and "ON" or "OFF"))
end, { desc = "Toggle Auto Format (Global)" })
map("n", "<leader>UF", function()
  local cur = vim.b.autoformat
  if cur == nil then
    cur = vim.g.autoformat
  end
  vim.b.autoformat = not cur
  vim.notify("Format on save (buffer): " .. (vim.b.autoformat and "ON" or "OFF"))
end, { desc = "Toggle Auto Format (Buffer)" })

-- Toggle inlay hints
map("n", "<leader>Uh", function()
  vim.lsp.inlay_hint.enable(not vim.lsp.inlay_hint.is_enabled({ bufnr = 0 }), { bufnr = 0 })
end, { desc = "Toggle Inlay Hints" })

-- Update: plugins + mason tools
-- vim.pack.update() opens a review buffer with the changes:
--   :w  -> apply the updates,  :q -> cancel
-- (treesitter parsers update automatically when nvim-treesitter updates)
map("n", "<leader>u", function()
  vim.notify("Updating plugins (vim.pack) and mason tools…")
  vim.cmd("MasonToolsUpdate")
  vim.pack.update()
end, { desc = "Update (plugins + mason)" })
