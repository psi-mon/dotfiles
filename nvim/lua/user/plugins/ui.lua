return {
  {
    "lunarvim/darkplus.nvim",
    lazy = false,
    priority = 1000,
    config = function() require "user.colorscheme" end,
  },
  { "nvim-tree/nvim-web-devicons", lazy = true },
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeOpen", "NvimTreeFocus", "NvimTreeFindFile" },
    config = function() require "user.nvim-tree" end,
  },
  {
    "akinsho/bufferline.nvim",
    version = "*",
    event = "VeryLazy",
    dependencies = { "moll/vim-bbye" },
    config = function() require "user.bufferline" end,
  },
  {
    "nvim-lualine/lualine.nvim",
    event = "VeryLazy",
    config = function() require "user.lualine" end,
  },
  {
    "goolord/alpha-nvim",
    event = "VimEnter",
    config = function() require "user.alpha" end,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    main = "ibl",
    event = { "BufReadPost", "BufNewFile" },
    config = function() require "user.indentline" end,
  },
  {
    "folke/which-key.nvim",
    event = "VeryLazy",
    config = function() require "user.whichkey" end,
  },
}
