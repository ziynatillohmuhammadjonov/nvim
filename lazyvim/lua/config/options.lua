-- LazyVim'ning standart sozlamalari ustiga qo'shimchalar.
-- Standartlar: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- TypeScript/JavaScript serveri
vim.g.lazyvim_ts_lsp = "vtsls"

-- Prettier faqat loyihada prettier config bo'lsa ishlaydi. Aks holda saqlaganda
-- begona fayllar to'liq qayta formatlanib, git diff shishib ketadi.
-- Eski configdagidek har doim formatlasin desangiz: false
vim.g.lazyvim_prettier_needs_config = true

vim.opt.scrolloff = 8 -- Kursor chetga yetmasdan ekran suriladi
vim.opt.hlsearch = false -- Qidiruvdan keyin sarg'ayib qolmasin
vim.opt.mousefocus = true -- Sichqoncha turgan oynaga fokus

-- Docker Compose fayllari o'z serverini olishi uchun
vim.filetype.add({
  pattern = {
    ["compose.*%.ya?ml"] = "yaml.docker-compose",
    ["docker%-compose.*%.ya?ml"] = "yaml.docker-compose",
  },
})
