return {
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function() require "user.telescope" end,
  },
  {
    -- maintained fork would be an option later; pattern detection only
    "ahmedkhalf/project.nvim",
    event = "VeryLazy",
    config = function() require "user.project" end,
  },
  {
    "windwp/nvim-autopairs",
    event = "InsertEnter",
    config = function() require "user.autopairs" end,
  },
  {
    "akinsho/toggleterm.nvim",
    version = "*",
    event = "VeryLazy", -- defines _LAZYGIT_TOGGLE() used by <leader>Gg
    config = function() require "user.toggleterm" end,
  },
  {
    "easymotion/vim-easymotion",
    event = "VeryLazy",
    init = function() require "user.easymotion" end,
  },
  { "christoomey/vim-tmux-navigator", lazy = false },
  { "LunarVim/bigfile.nvim", lazy = false },
  { "ThePrimeagen/vim-be-good", cmd = "VimBeGood" },
  { "github/copilot.vim", event = "InsertEnter", cmd = "Copilot" },
  {
    "puremourning/vimspector",
    event = "VeryLazy",
    init = function() require("user.vimspector").setup() end,
  },
}
