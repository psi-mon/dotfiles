return {
  {
    "hrsh7th/nvim-cmp",
    event = { "InsertEnter", "CmdlineEnter" },
    dependencies = {
      "hrsh7th/cmp-buffer",
      "hrsh7th/cmp-path",
      "hrsh7th/cmp-nvim-lsp",
      "hrsh7th/cmp-nvim-lua",
      "saadparwaiz1/cmp_luasnip",
      { "L3MON4D3/LuaSnip", version = "v2.*", dependencies = { "rafamadriz/friendly-snippets" } },
    },
    config = function() require "user.cmp" end,
  },
  {
    -- formatter runner (replaces the archived null-ls)
    "stevearc/conform.nvim",
    cmd = "ConformInfo",
    keys = {
      { "<leader>lf", function() require("conform").format { async = true, lsp_format = "fallback" } end, desc = "Format" },
    },
    opts = {
      formatters_by_ft = {
        python = { "black" },
        javascript = { "prettier" },
        javascriptreact = { "prettier" },
        typescript = { "prettier" },
        typescriptreact = { "prettier" },
        json = { "prettier" },
        css = { "prettier" },
        html = { "prettier" },
        markdown = { "prettier" },
        yaml = { "prettier" },
      },
      formatters = {
        prettier = { prepend_args = { "--no-semi", "--single-quote", "--jsx-single-quote" } },
        black = { prepend_args = { "--fast" } },
      },
    },
  },
  {
    -- makes native gc/gcc commenting context-aware (JSX, embedded languages)
    "JoosepAlviste/nvim-ts-context-commentstring",
    event = "VeryLazy",
    config = function()
      require("ts_context_commentstring").setup { enable_autocmd = false }
      local get_option = vim.filetype.get_option
      vim.filetype.get_option = function(filetype, option)
        return option == "commentstring"
            and require("ts_context_commentstring.internal").calculate_commentstring()
          or get_option(filetype, option)
      end
    end,
  },
}
