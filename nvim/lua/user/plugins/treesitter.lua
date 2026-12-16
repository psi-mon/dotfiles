return {
  {
    -- parser installer (replaces the archived nvim-treesitter).
    -- Highlighting itself is built into Neovim; this only manages parsers.
    "romus204/tree-sitter-manager.nvim",
    lazy = false,
    config = function() require "user.treesitter" end,
  },
  { "HiPhish/rainbow-delimiters.nvim", event = { "BufReadPost", "BufNewFile" } },
}
