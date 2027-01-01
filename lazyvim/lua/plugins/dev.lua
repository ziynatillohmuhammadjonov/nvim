-- Debug va testlar.
return {
  -- Adapterlar mason.nvim ro'yxatida, ikkinchi marta o'rnatishga urinmasin
  { "jay-babu/mason-nvim-dap.nvim", opts = { automatic_installation = false } },

  {
    "mfussenegger/nvim-dap",
    -- stylua: ignore
    keys = {
      { "<F5>", function() require("dap").continue() end, desc = "Debug: Start/Continue" },
      { "<F10>", function() require("dap").step_over() end, desc = "Debug: Step Over" },
      { "<F11>", function() require("dap").step_into() end, desc = "Debug: Step Into" },
      { "<F12>", function() require("dap").step_out() end, desc = "Debug: Step Out" },
    },
    opts = function()
      local dap = require("dap")

      dap.adapters.php = { type = "executable", command = "php-debug-adapter" }
      dap.configurations.php = {
        {
          type = "php",
          request = "launch",
          name = "Laravel: Xdebug (9003)",
          port = 9003,
          pathMappings = { ["/var/www/html"] = "${workspaceFolder}" },
        },
      }

      -- typescript extra o'z ro'yxatini bo'sh bo'lsagina to'ldiradi, shuning uchun qo'shib qo'yamiz
      for _, ft in ipairs({ "typescript", "javascript" }) do
        dap.configurations[ft] = dap.configurations[ft] or {}
        table.insert(dap.configurations[ft], {
          type = "pwa-node",
          request = "attach",
          name = "NestJS: Attach (9229)",
          address = "localhost",
          port = 9229,
          cwd = "${workspaceFolder}",
          sourceMaps = true,
        })
      end
    end,
  },

  {
    "nvim-neotest/neotest",
    dependencies = { "marilari88/neotest-vitest", "nvim-neotest/neotest-jest" },
    opts = { adapters = { "neotest-vitest", "neotest-jest" } },
  },
}
