# Keeping Neovim up to date

This config runs on **Neovim 0.13** with **lazy.nvim** as plugin manager
(Packer was removed in December 2026: it has been unmaintained since 2023).
There are four layers that update independently. Update them in this order.

| Layer | What it is | Update with | Pinned in |
|---|---|---|---|
| 1. Neovim | the editor itself | `brew upgrade neovim` | Homebrew |
| 2. Plugins | everything in `lua/user/plugins/*.lua` | `:Lazy sync` (`<leader>ps`) | `lazy-lock.json` (in dotfiles) |
| 3. LSP servers | lua_ls, pyright, jsonls, rust_analyzer | `:Mason` then `U` | Mason (not pinned) |
| 4. Treesitter parsers | syntax trees per language | `:TSUpdate` (`<leader>pt`) | tree-sitter-manager |

Leader is `Space`. All plugin commands are also under `<leader>p` in which-key.

---

## Routine update (every few weeks)

```zsh
cd ~/dotfiles && git pull               # get the config / lockfile from other machines
brew update && brew upgrade neovim tree-sitter-cli
nvim --version | head -1                # note the version
```

Inside Neovim:

1. `:Lazy sync` – installs missing, removes unused, updates all plugins and
   rewrites `lazy-lock.json`. Read the commit log it shows: lines marked
   breaking (`feat!`, `BREAKING`) are the ones that can break a config.
2. `:TSUpdate` – rebuilds treesitter parsers (needed after a Neovim upgrade).
3. `:Mason` – press `U` to update all LSP servers.
4. `:checkhealth` – fix anything red. Useful subsets:
   `:checkhealth lazy`, `:checkhealth vim.lsp`, `:checkhealth vim.deprecated`.
5. `:restart` – reload Neovim in place and watch for startup errors.

If all is fine, commit the lockfile so every machine gets the same versions:

```zsh
cd ~/dotfiles && git add nvim/lazy-lock.json && git commit -m "nvim: update plugins"
```

`:Lazy` shows a badge when updates are available (it checks once a day in the
background and does not nag).

## When an update breaks something

1. Read the error: the path in it names the plugin (`.../lazy/<plugin>/...`)
   or your own file (`lua/user/<file>.lua`).
2. Roll everything back to the last committed versions:
   ```zsh
   cd ~/dotfiles && git checkout nvim/lazy-lock.json
   ```
   then in Neovim `:Lazy restore` (`<leader>pr`).
3. Or roll back one plugin: in `:Lazy`, put the cursor on it and press `r`
   (restore), or pin it in its spec, e.g. `commit = "abc123"` or `version = "v1.2.*"`,
   until you have time to adapt the config.
4. Check the plugin's README / CHANGELOG for the new setup options.

## Neovim major upgrades (0.13 → 0.14 …)

Breaking changes come with every minor release. Before upgrading:

1. Read `:help news` (or https://neovim.io/doc/user/news.html) – section
   *BREAKING CHANGES* and *DEPRECATIONS*.
2. After `brew upgrade neovim`: `:Lazy sync`, `:TSUpdate`, then
   `:checkhealth vim.deprecated` and fix every API it lists in `lua/user/`.
3. If it is a bad moment, hold Neovim back: `brew pin neovim`
   (later `brew unpin neovim`).

## Adding / removing plugins

- Add: put a spec in the matching file in `lua/user/plugins/`
  (`ui`, `editor`, `coding`, `lsp`, `treesitter`, `git`), restart, lazy installs it.
  Put its config in `lua/user/<name>.lua` and call it from `config = function() ... end`.
- Remove: delete the spec, restart, run `:Lazy clean`.
- Add an LSP server: add its name to `servers` in `lua/user/lsp/init.lua`
  (names: `:help lspconfig-all`); optional settings go in
  `lua/user/lsp/settings/<server>.lua`. Mason installs it on next start.
- Add a formatter: add it to `formatters_by_ft` in `lua/user/plugins/coding.lua`
  (conform.nvim). The binary must be on `PATH` (brew) or installed via `:Mason`.
- Add a treesitter language: nothing to do, it installs the first time you
  open such a file. To pin it, add it to `ensure_installed` in
  `lua/user/treesitter.lua`, or use `:TSManager`.

## Fresh machine

```zsh
brew bundle --file ~/dotfiles/Brewfiles/work/Brewfile   # neovim, ripgrep, fd, node, tree-sitter-cli, lazygit
ln -s ~/dotfiles/nvim ~/.config/nvim
nvim                                                     # lazy.nvim bootstraps itself and installs
```

Then `:Lazy restore` to get exactly the versions in `lazy-lock.json`.
A Nerd Font (v3) must be set in the terminal for the icons.

## Watch list (things likely to need attention)

- **tree-sitter-manager.nvim** – installs treesitter parsers (replaced the
  archived nvim-treesitter in Dec 2026). Neovim does the highlighting itself;
  the plugin only builds parsers, so it needs `tree-sitter-cli`, git and a C
  compiler (Xcode CLT). `:TSManager` shows every parser and lets you install
  (`i`), update (`u`) or remove (`x`). If parsers fail to build after a Neovim
  upgrade, run `:TSUpdate!` to force a rebuild of all of them.
- **project.nvim** (`ahmedkhalf`) – unmaintained since 2023. Works with
  pattern detection; replace with a maintained fork if it errors.
- **darkplus.nvim** – old but only highlight groups; swap colorscheme in
  `lua/user/colorscheme.lua` if it ever breaks.
- **vimspector** – needs Python 3 for Neovim; `:checkhealth provider` shows it.
- **Built-ins that replaced plugins** (don't re-add them): commenting
  (`gc`/`gcc`, was Comment.nvim), module cache (`vim.loader`, was impatient),
  document highlight (was vim-illuminate), LSP setup (`vim.lsp.config`, was
  lspconfig's `setup{}`), LSP borders (`winborder`).

## Quick reference

| Task | Command | Key |
|---|---|---|
| Plugin UI | `:Lazy` | `<leader>pp` |
| Update plugins | `:Lazy sync` | `<leader>ps` |
| Undo plugin update | `:Lazy restore` | `<leader>pr` |
| Startup time | `:Lazy profile` | `<leader>pS` |
| LSP servers | `:Mason` | `<leader>pm` |
| Parsers | `:TSUpdate` / `:TSManager` | `<leader>pt` |
| Health | `:checkhealth` | |
| LSP status | `:checkhealth vim.lsp` | `<leader>li` |
| Formatter status | `:ConformInfo` | |
| Reload Neovim | `:restart` | |
