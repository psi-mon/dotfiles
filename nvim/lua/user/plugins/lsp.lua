return {
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    cmd = { "Mason", "LspInstall" },
    dependencies = {
      { "mason-org/mason.nvim", opts = { ui = { border = "rounded" } } },
      "neovim/nvim-lspconfig", -- server definitions (lsp/*.lua)
      "hrsh7th/cmp-nvim-lsp",
    },
    config = function() require "user.lsp" end,
  },
}
