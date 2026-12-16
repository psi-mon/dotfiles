-- which-key v3: setup + wk.add() spec (replaces the old register() table)
local wk = require "which-key"

wk.setup {
  preset = "classic",
  win = { border = "rounded", padding = { 2, 2 } },
  plugins = {
    marks = true,
    registers = true,
    spelling = { enabled = true, suggestions = 20 },
    presets = {
      operators = false,
      motions = true,
      text_objects = true,
      windows = true,
      nav = true,
      z = true,
      g = true,
    },
  },
  icons = { breadcrumb = "»", separator = "➜", group = "+", mappings = false },
}

local function save_to_devonthink()
  local filename = vim.fn.input "Enter filename: "
  if filename == "" then
    return
  end
  local path = vim.fn.expand "~/Library/Application Support/DEVONthink 3/Inbox/" .. filename
  vim.cmd.write(vim.fn.fnameescape(path))
end

local tb = function(picker, opts)
  return function()
    require("telescope.builtin")[picker](opts and require("telescope.themes").get_dropdown(opts) or nil)
  end
end

wk.add {
  { "<leader>a", "<cmd>Alpha<cr>", desc = "Alpha" },
  { "<leader>b", tb("buffers", { previewer = false }), desc = "Buffers" },
  { "<leader>e", "<cmd>NvimTreeToggle<cr>", desc = "Explorer" },
  { "<leader>w", "<cmd>w!<cr>", desc = "Save" },
  { "<leader>q", "<cmd>q!<cr>", desc = "Quit" },
  { "<leader>c", "<cmd>Bdelete!<cr>", desc = "Close Buffer" },
  { "<leader>h", "<cmd>nohlsearch<cr>", desc = "No Highlight" },
  { "<leader>f", tb("find_files", { previewer = false }), desc = "Find files" },
  { "<leader>F", "<cmd>Telescope live_grep theme=ivy<cr>", desc = "Find Text" },
  { "<leader>P", function() require("telescope").extensions.projects.projects() end, desc = "Projects" },
  { "<leader>j", group = "Jump forward" },
  { "<leader>J", group = "Jump everywhere" },

  { "<leader>T", group = "Tools" },
  { "<leader>Tp", '<cmd>tabnew | r !pbpaste | jq "fromjson"<cr>', desc = "Pretty Json" },
  { "<leader>Td", save_to_devonthink, desc = "Save to Devonthink" },

  { "<leader>p", group = "Plugins (lazy)" },
  { "<leader>pp", "<cmd>Lazy<cr>", desc = "Open Lazy" },
  { "<leader>ps", "<cmd>Lazy sync<cr>", desc = "Sync (install+clean+update)" },
  { "<leader>pu", "<cmd>Lazy update<cr>", desc = "Update" },
  { "<leader>pi", "<cmd>Lazy install<cr>", desc = "Install" },
  { "<leader>pc", "<cmd>Lazy check<cr>", desc = "Check for updates" },
  { "<leader>pr", "<cmd>Lazy restore<cr>", desc = "Restore from lazy-lock.json" },
  { "<leader>pS", "<cmd>Lazy profile<cr>", desc = "Startup profile" },
  { "<leader>pm", "<cmd>Mason<cr>", desc = "Mason (LSP servers)" },
  { "<leader>pt", "<cmd>TSUpdate<cr>", desc = "Update treesitter parsers" },

  { "<leader>G", group = "Git" },
  { "<leader>Gg", function() _LAZYGIT_TOGGLE() end, desc = "Lazygit" },
  { "<leader>Gj", function() require("gitsigns").nav_hunk "next" end, desc = "Next Hunk" },
  { "<leader>Gk", function() require("gitsigns").nav_hunk "prev" end, desc = "Prev Hunk" },
  { "<leader>Gl", function() require("gitsigns").blame_line() end, desc = "Blame" },
  { "<leader>Gp", function() require("gitsigns").preview_hunk() end, desc = "Preview Hunk" },
  { "<leader>Gr", function() require("gitsigns").reset_hunk() end, desc = "Reset Hunk" },
  { "<leader>GR", function() require("gitsigns").reset_buffer() end, desc = "Reset Buffer" },
  { "<leader>Gs", function() require("gitsigns").stage_hunk() end, desc = "Stage / unstage Hunk" },
  { "<leader>Go", "<cmd>Telescope git_status<cr>", desc = "Open changed file" },
  { "<leader>Gb", "<cmd>Telescope git_branches<cr>", desc = "Checkout branch" },
  { "<leader>Gc", "<cmd>Telescope git_commits<cr>", desc = "Checkout commit" },
  { "<leader>Gd", "<cmd>Gitsigns diffthis HEAD<cr>", desc = "Diff" },

  { "<leader>l", group = "LSP" },
  { "<leader>la", vim.lsp.buf.code_action, desc = "Code Action" },
  { "<leader>ld", "<cmd>Telescope diagnostics bufnr=0<cr>", desc = "Document Diagnostics" },
  { "<leader>lw", "<cmd>Telescope diagnostics<cr>", desc = "Workspace Diagnostics" },
  -- <leader>lf (Format) is defined by conform.nvim
  { "<leader>li", "<cmd>checkhealth vim.lsp<cr>", desc = "Info" },
  { "<leader>lI", "<cmd>Mason<cr>", desc = "Installer Info" },
  { "<leader>lj", function() vim.diagnostic.jump { count = 1, float = true } end, desc = "Next Diagnostic" },
  { "<leader>lk", function() vim.diagnostic.jump { count = -1, float = true } end, desc = "Prev Diagnostic" },
  { "<leader>ll", vim.lsp.codelens.run, desc = "CodeLens Action" },
  { "<leader>lq", vim.diagnostic.setloclist, desc = "Quickfix" },
  { "<leader>lr", vim.lsp.buf.rename, desc = "Rename" },
  { "<leader>ls", "<cmd>Telescope lsp_document_symbols<cr>", desc = "Document Symbols" },
  { "<leader>lS", "<cmd>Telescope lsp_dynamic_workspace_symbols<cr>", desc = "Workspace Symbols" },

  { "<leader>s", group = "Search" },
  { "<leader>sb", "<cmd>Telescope git_branches<cr>", desc = "Checkout branch" },
  { "<leader>sc", "<cmd>Telescope colorscheme<cr>", desc = "Colorscheme" },
  { "<leader>sh", "<cmd>Telescope help_tags<cr>", desc = "Find Help" },
  { "<leader>sM", "<cmd>Telescope man_pages<cr>", desc = "Man Pages" },
  { "<leader>sr", "<cmd>Telescope oldfiles<cr>", desc = "Open Recent File" },
  { "<leader>sR", "<cmd>Telescope registers<cr>", desc = "Registers" },
  { "<leader>sk", "<cmd>Telescope keymaps<cr>", desc = "Keymaps" },
  { "<leader>sC", "<cmd>Telescope commands<cr>", desc = "Commands" },

  { "<leader>v", group = "Vimspector" },
  { "<leader>vG", function() require("user.vimspector").generate_debug_profile() end, desc = "Generate Debug Profile" },
  { "<leader>vI", "<cmd>VimspectorInstall<cr>", desc = "Install" },
  { "<leader>vU", "<cmd>VimspectorUpdate<cr>", desc = "Update" },
  { "<leader>vR", "<cmd>call vimspector#RunToCursor()<cr>", desc = "Run to Cursor" },
  { "<leader>vc", "<cmd>call vimspector#Continue()<cr>", desc = "Continue" },
  { "<leader>vi", "<cmd>call vimspector#StepInto()<cr>", desc = "Step Into" },
  { "<leader>vo", "<cmd>call vimspector#StepOver()<cr>", desc = "Step Over" },
  { "<leader>vs", "<cmd>call vimspector#Launch()<cr>", desc = "Start" },
  { "<leader>vt", "<cmd>call vimspector#ToggleBreakpoint()<cr>", desc = "Toggle Breakpoint" },
  { "<leader>vu", "<cmd>call vimspector#StepOut()<cr>", desc = "Step Out" },
  { "<leader>vS", "<cmd>call vimspector#Stop()<cr>", desc = "Stop" },
  { "<leader>vr", "<cmd>call vimspector#Restart()<cr>", desc = "Restart" },
  { "<leader>vx", "<cmd>VimspectorReset<cr>", desc = "Reset" },
  { "<leader>vH", function() require("user.vimspector").toggle_human_mode() end, desc = "Toggle HUMAN mode" },
}
