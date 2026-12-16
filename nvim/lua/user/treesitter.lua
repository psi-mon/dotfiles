-- tree-sitter-manager.nvim: installs parsers + queries into
-- stdpath("data")/site and turns on treesitter highlighting.
-- Needs: tree-sitter CLI (brew "tree-sitter-cli"), git, a C compiler.
-- Commands: :TSManager (UI), :TSInstall, :TSUpdate, :TSUninstall
require("tree-sitter-manager").setup {
  ensure_installed = {
    "rust", "typescript", "tsx", "javascript", "python", "json",
    "bash", "latex",
  },
  -- install a parser automatically the first time a filetype is opened
  auto_install = true,
  -- these ship with Neovim itself, don't build them again
  noauto_install = { "c", "lua", "markdown", "markdown_inline", "query", "vim", "vimdoc" },
  highlight = true,
}
