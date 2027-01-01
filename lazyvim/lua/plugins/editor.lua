return {
  -- nvim oynalari va tmux panellari orasida bir xil <C-h/j/k/l>
  {
    "christoomey/vim-tmux-navigator",
    init = function()
      vim.g.tmux_navigator_no_mappings = 1
    end,
    cmd = { "TmuxNavigateLeft", "TmuxNavigateDown", "TmuxNavigateUp", "TmuxNavigateRight" },
  },

  -- Bir nechta kursor: <C-n> so'zni tanlaydi, yana <C-n> keyingisini qo'shadi
  {
    "mg979/vim-visual-multi",
    event = "LazyFile",
    init = function()
      vim.g.VM_default_mappings = 0
      vim.g.VM_maps = {
        ["Find Under"] = "<C-n>",
        ["Find Subword Under"] = "<C-n>",
        ["Select All"] = "<leader>sA",
        ["Skip Region"] = "<C-x>",
        ["Remove Region"] = "<C-p>",
      }
    end,
  },

  -- f/F/t/T oddiy vim'dagidek ishlasin
  { "folke/flash.nvim", opts = { modes = { char = { enabled = false } } } },

  { "nvim-treesitter/nvim-treesitter-context", opts = { max_lines = 5 } },

  {
    "lewis6991/gitsigns.nvim",
    opts = { current_line_blame = true, current_line_blame_opts = { delay = 500 } },
  },

  {
    "folke/which-key.nvim",
    opts = { spec = { { "<leader>l", group = "lsp" }, { "<leader>h", group = "hunk" } } },
  },

  {
    "folke/snacks.nvim",
    -- stylua: ignore
    keys = {
      { "<leader>fg", function() LazyVim.pick("live_grep")() end, desc = "Matn qidirish" },
      { "<leader>fh", function() Snacks.picker.help() end, desc = "Help" },
      { "<leader>fr", function() Snacks.picker.recent({ filter = { cwd = true } }) end, desc = "Oxirgi fayllar (loyiha)" },
      { "<leader>fR", function() Snacks.picker.recent() end, desc = "Oxirgi fayllar (hammasi)" },
    },
    opts = {
      dashboard = {
        preset = {
          header = [[
  ______  _____ __     __ _   _         _______  _____  _       _         ____  _    _ 
 |___  / |_   _|\ \   / /| \ | |    /\  |__   __||_   _|| |     | |       / __ \| |  | |
    / /    | |   \ \_/ / |  \| |   /  \    | |     | |  | |     | |      | |  | | |__| |
   / /     | |    \   /  | . ` |  / /\ \   | |     | |  | |     | |      | |  | |  __  |
  / /__   _| |_    | |   | |\  | / ____ \  | |    _| |_ | |____ | |____  | |__| | |  | |
 /_____| |_____|   |_|   |_| \_|/_/    \_\ |_|   |_____||______||______|  \____/|_|  |_|]],
        },
      },
    },
  },
}
