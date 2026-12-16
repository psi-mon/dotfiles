local M = {}

M.capabilities = function()
  local caps = vim.lsp.protocol.make_client_capabilities()
  local ok, cmp_nvim_lsp = pcall(require, "cmp_nvim_lsp")
  if ok then
    caps = cmp_nvim_lsp.default_capabilities(caps)
  end
  return caps
end

local function lsp_keymaps(bufnr)
  local function map(lhs, rhs, desc)
    vim.keymap.set("n", lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
  end
  map("<leader>gD", vim.lsp.buf.declaration, "Declaration")
  map("<leader>gd", vim.lsp.buf.definition, "Definition")
  map("K", vim.lsp.buf.hover, "Hover")
  map("<leader>gi", vim.lsp.buf.implementation, "Implementation")
  map("<leader>gr", vim.lsp.buf.references, "References")
  map("<leader>gl", vim.diagnostic.open_float, "Line diagnostics")
  map("<leader>ge", function() vim.diagnostic.jump { count = 1, float = true } end, "Next diagnostic")
  map("<leader>gE", function() vim.diagnostic.jump { count = -1, float = true } end, "Prev diagnostic")
  map("<leader>li", "<cmd>checkhealth vim.lsp<cr>", "LSP info")
  map("<leader>lI", "<cmd>Mason<cr>", "Mason")
  map("<leader>la", vim.lsp.buf.code_action, "Code action")
  map("<leader>lr", vim.lsp.buf.rename, "Rename")
  map("<leader>ls", vim.lsp.buf.signature_help, "Signature help")
  map("<leader>lq", vim.diagnostic.setloclist, "Diagnostics to loclist")
end

M.setup = function()
  vim.diagnostic.config {
    virtual_text = false,
    signs = {
      text = {
        [vim.diagnostic.severity.ERROR] = "\u{f057}",
        [vim.diagnostic.severity.WARN] = "\u{f071}",
        [vim.diagnostic.severity.HINT] = "\u{f0eb}",
        [vim.diagnostic.severity.INFO] = "\u{f05a}",
      },
    },
    update_in_insert = true,
    underline = true,
    severity_sort = true,
    float = { focusable = true, style = "minimal", border = "rounded", source = true, header = "", prefix = "" },
  }

  -- rounded borders for hover / signature help (replaces vim.lsp.with)
  vim.o.winborder = "rounded"

  vim.api.nvim_create_autocmd("LspAttach", {
    group = vim.api.nvim_create_augroup("user_lsp_attach", { clear = true }),
    callback = function(args)
      local client = vim.lsp.get_client_by_id(args.data.client_id)
      local bufnr = args.buf
      lsp_keymaps(bufnr)
      if not client then
        return
      end
      -- formatting comes from conform.nvim (prettier / black) for these
      if client.name == "ts_ls" or client.name == "lua_ls" then
        client.server_capabilities.documentFormattingProvider = false
      end
      -- highlight other uses of the word under the cursor (replaces vim-illuminate)
      if client:supports_method "textDocument/documentHighlight" then
        local group = vim.api.nvim_create_augroup("user_lsp_highlight_" .. bufnr, { clear = true })
        vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
          group = group, buffer = bufnr, callback = vim.lsp.buf.document_highlight,
        })
        vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
          group = group, buffer = bufnr, callback = vim.lsp.buf.clear_references,
        })
      end
    end,
  })
end

return M
