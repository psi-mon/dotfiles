-- LSP on Neovim 0.11+ native config (vim.lsp.config / vim.lsp.enable).
-- nvim-lspconfig only supplies the default server definitions;
-- mason installs the servers and mason-lspconfig enables them.
local handlers = require "user.lsp.handlers"
handlers.setup()

local servers = { "lua_ls", "pyright", "jsonls", "rust_analyzer" }

-- defaults shared by every server
vim.lsp.config("*", { capabilities = handlers.capabilities() })

-- per-server settings from lua/user/lsp/settings/<server>.lua
for _, server in ipairs(servers) do
  local ok, opts = pcall(require, "user.lsp.settings." .. server)
  if ok then
    vim.lsp.config(server, opts)
  end
end

require("mason-lspconfig").setup {
  ensure_installed = servers,
  automatic_enable = true, -- vim.lsp.enable() every server Mason installed
}
