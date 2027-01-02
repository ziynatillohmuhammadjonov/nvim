-- install.sh va install.ps1 chaqiradi: configdagi barcha Mason paketlari va treesitter parserlarini
-- o'rnatib, tugashini kutadi. Ro'yxat shu yerda emas, lua/plugins va lazyvim.json da.
local function say(msg)
  io.stdout:write("\n" .. msg .. "\n")
end

require("lazy").load({ plugins = { "mason.nvim" } })
local registry = require("mason-registry")
registry.refresh()

-- Mason ro'yxati + LSP serverlar + LazyVim'ga kerak tree-sitter-cli
local wanted = { ["tree-sitter-cli"] = true }
for _, name in ipairs(LazyVim.opts("mason.nvim").ensure_installed or {}) do
  wanted[name] = true
end
local packages = require("mason-lspconfig.mappings").get_mason_map().lspconfig_to_package
for server, opts in pairs(LazyVim.opts("nvim-lspconfig").servers) do
  local off = opts == false or (type(opts) == "table" and (opts.enabled == false or opts.mason == false))
  if packages[server] and not off then
    wanted[packages[server]] = true
  end
end

local names = vim.tbl_keys(wanted)
table.sort(names)
for _, name in ipairs(names) do
  local pkg = registry.get_package(name)
  if not pkg:is_installed() and not pkg:is_installing() then
    pkg:install()
  end
end
vim.wait(10 * 60 * 1000, function()
  return vim.iter(names):all(function(name)
    return not registry.get_package(name):is_installing()
  end)
end, 200)

local failed = vim.tbl_filter(function(name)
  return not registry.is_installed(name)
end, names)
say(("Mason: %d/%d paket o'rnatildi"):format(#names - #failed, #names))

local parsers = LazyVim.dedup(LazyVim.opts("nvim-treesitter").ensure_installed)
require("lazy").load({ plugins = { "nvim-treesitter" } })
require("nvim-treesitter").install(parsers):wait(10 * 60 * 1000)
local installed = require("nvim-treesitter").get_installed("parsers")
local missing = vim.tbl_filter(function(lang)
  return not vim.tbl_contains(installed, lang)
end, parsers)
say(("Treesitter: %d/%d parser o'rnatildi"):format(#parsers - #missing, #parsers))

if #failed > 0 then
  say("O'rnatilmadi: " .. table.concat(failed, ", ") .. " (sababi: :MasonLog)")
end
if #missing > 0 then
  say("O'rnatilmadi: " .. table.concat(missing, ", ") .. " (parserlar, sababi to'liq logda)")
end
if #failed + #missing > 0 then
  vim.cmd("cquit 1")
end
vim.cmd("qa!")
