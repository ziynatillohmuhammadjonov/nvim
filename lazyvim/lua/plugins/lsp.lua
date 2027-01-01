-- JS/TS serveri (vtsls), eslint va tailwind lazyvim.json dagi extras orqali keladi.
local definition = function()
  Snacks.picker.lsp_definitions()
end
local references = function()
  Snacks.picker.lsp_references()
end

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      diagnostics = { update_in_insert = true },
      servers = {
        ["*"] = {
          -- gd, gr, gy, gD, K LazyVim'da tayyor. Bular eski configdagi qo'shimchalar.
          -- stylua: ignore
          keys = {
            { "gi", function() Snacks.picker.lsp_implementations() end, desc = "Goto Implementation", has = "implementation" },
            { "gt", function() Snacks.picker.lsp_type_definitions() end, desc = "Goto Type Definition", has = "typeDefinition" },
            { "gl", vim.diagnostic.open_float, desc = "Xato tafsiloti" },
            { "<leader>lr", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
            { "<leader>la", vim.lsp.buf.code_action, desc = "Code Action", mode = { "n", "x" }, has = "codeAction" },
            { "<leader>ld", function() Snacks.picker.diagnostics_buffer() end, desc = "Fayl xatolari" },
            { "<leader>lf", function() LazyVim.format({ force = true }) end, desc = "Formatlash", mode = { "n", "x" } },
          },
        },
        vtsls = {
          settings = {
            -- Saqlaganda tsserver faylni o'zicha qayta formatlamasin
            typescript = { format = { enable = false } },
            javascript = { format = { enable = false } },
          },
        },
        intelephense = {
          settings = {
            intelephense = {
              files = { maxSize = 5000000 }, -- _ide_helper.php kabi katta fayllar uchun
            },
          },
        },
        -- PHP'da tailwind kerak emas (blade'da qoladi), Docker yaratgan papkalarda xato berardi
        tailwindcss = { filetypes_exclude = { "markdown", "php" } },
        emmet_language_server = {},
        bashls = {}, -- shellcheck'ni o'zi ishlatadi
        marksman = {},

        -- Bu serverlar saqlaganda faylni qayta formatlamasin. Loyihada prettier/ruff
        -- configi bo'lsa, formatlashni conform bajaradi (quyida).
        html = { init_options = { provideFormatter = false } },
        cssls = { init_options = { provideFormatter = false } },
        jsonls = { init_options = { provideFormatter = false } },
        yamlls = { settings = { yaml = { format = { enable = false } } } },
      },
    },
  },

  -- LSP'dan tashqari asboblar: birinchi ochishda Mason o'zi o'rnatadi
  {
    "mason-org/mason.nvim",
    opts = {
      ensure_installed = {
        "shellcheck",
        "shfmt",
        "blade-formatter",
        "php-debug-adapter",
        "debugpy",
      },
    },
  },

  -- <leader>gd / <leader>gr: LazyVim'da gd "Git Diff" edi, u <leader>gv ga ko'chdi
  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      { "<leader>gd", definition, desc = "Goto Definition" },
      { "<leader>gr", references, desc = "References" },
      { "<leader>gv", function() Snacks.picker.git_diff() end, desc = "Git Diff (hunks)" },
    },
  },

  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "php",
        "php_only",
        "phpdoc",
        "blade",
        "css",
        "scss",
        "sql",
        "graphql",
        "nginx",
        "make",
        "ini",
        "csv",
      },
    },
  },

  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        php = { "pint" },
        blade = { "blade-formatter" },
        python = { "ruff_format" },
      },
      formatters = {
        -- Pint PHP talab qiladi. Kompyuterda php bo'lmasa (faqat Docker), intelephense formatlaydi.
        pint = {
          condition = function()
            return vim.fn.executable("php") == 1
          end,
        },
        -- Qolganlari faqat loyihada o'z configi bo'lsa ishlaydi
        ["blade-formatter"] = {
          condition = function(_, ctx)
            return vim.fs.root(ctx.filename, { ".bladeformatterrc.json", ".bladeformatterrc" }) ~= nil
          end,
        },
        ruff_format = {
          condition = function(_, ctx)
            return vim.fs.root(ctx.filename, { "ruff.toml", ".ruff.toml", "pyproject.toml" }) ~= nil
          end,
        },
      },
    },
  },
}
