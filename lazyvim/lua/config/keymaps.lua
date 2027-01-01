-- Eski custom nvim'dan ko'chirilgan tugmalar.
-- LSP tugmalari (gd, gr, gi ...) lua/plugins/lsp.lua ichida.
local map = vim.keymap.set
local del = function(mode, lhs)
  pcall(vim.keymap.del, mode, lhs)
end

-- jk -> Normal rejim
map({ "i", "x" }, "jk", "<Esc>", { desc = "Normal rejim" })

-- Terminalda ham jk. Lazygit kabi TUI'larda j/k harakat tugmasi, ularga tegmaymiz.
local function terminal_jk(buf)
  if vim.bo[buf].buftype == "terminal" and not vim.api.nvim_buf_get_name(buf):find("lazygit", 1, true) then
    map("t", "jk", [[<C-\><C-n>]], { buffer = buf, desc = "Normal rejim" })
  end
end
vim.api.nvim_create_autocmd("TermOpen", {
  group = vim.api.nvim_create_augroup("user_terminal_jk", { clear = true }),
  callback = function(ev)
    terminal_jk(ev.buf)
  end,
})
-- Bu fayl VeryLazy'da yuklanadi: undan oldin ochilgan terminallar ham qolib ketmasin
vim.tbl_map(terminal_jk, vim.api.nvim_list_bufs())

-- Oynalar
map("n", "|", "<cmd>vsplit<cr>", { desc = "Vertikal bo'lish" })
map("n", "\\", "<cmd>split<cr>", { desc = "Gorizontal bo'lish", nowait = true })
map("n", "<leader>z", "<cmd>only<cr>", { desc = "Faqat shu oyna" })

-- Bufferlar. <C-i> alohida yoziladi, aks holda <Tab> uni yutib yuboradi
-- va gd / <C-o> dan keyin oldinga qaytib bo'lmaydi.
map("n", "<Tab>", "<cmd>BufferLineCycleNext<cr>", { desc = "Keyingi buffer" })
map("n", "<S-Tab>", "<cmd>BufferLineCyclePrev<cr>", { desc = "Oldingi buffer" })
map("n", "<C-i>", "<C-i>", { desc = "Jump list: oldinga" })

-- Insert rejimida harakat
map("i", "<C-b>", "<Left>", { desc = "Bitta belgi orqaga" })
map("i", "<C-f>", "<Right>", { desc = "Bitta belgi oldinga" })
map("i", "<C-a>", "<C-o>^", { desc = "Qator boshi" })
map("i", "<C-e>", "<End>", { desc = "Qator oxiri" })

-- <C-/> komment (LazyVim'da terminal edi), <C-\> terminal
for _, lhs in ipairs({ "<C-/>", "<C-_>" }) do
  del("t", lhs)
  map("n", lhs, "gcc", { remap = true, desc = "Komment" })
  map("x", lhs, "gc", { remap = true, desc = "Komment" })
end
map({ "n", "t" }, [[<C-\>]], function()
  Snacks.terminal.toggle(nil, { cwd = LazyVim.root() })
end, { desc = "Terminal" })

map("n", "<leader>ya", "<cmd>%y<cr>", { desc = "Butun faylni nusxalash" })
map("n", "<A-f>", "za", { desc = "Kodni yig'ish/ochish" })

-- Git hunk
map("n", "<leader>hr", "<cmd>Gitsigns reset_hunk<cr>", { desc = "O'zgarishni qaytarish" })
map("n", "<leader>hp", "<cmd>Gitsigns preview_hunk<cr>", { desc = "O'zgarishni ko'rish" })

-- <leader>l endi LSP guruhi, Lazy oynasi <leader>L da
del("n", "<leader>l")
map("n", "<leader>L", "<cmd>Lazy<cr>", { desc = "Lazy" })

-- Oynalar orasida yurish: chetga yetganda tmux paneliga o'tadi
map("n", "<C-h>", "<cmd>TmuxNavigateLeft<cr>", { desc = "Chap oyna/panel" })
map("n", "<C-j>", "<cmd>TmuxNavigateDown<cr>", { desc = "Pastki oyna/panel" })
map("n", "<C-k>", "<cmd>TmuxNavigateUp<cr>", { desc = "Yuqori oyna/panel" })
map("n", "<C-l>", "<cmd>TmuxNavigateRight<cr>", { desc = "O'ng oyna/panel" })
