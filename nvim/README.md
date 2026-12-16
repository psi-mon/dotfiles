# Neovim config

Originally based on https://github.com/LunarVim/Neovim-from-scratch,
migrated in December 2026 from Packer to lazy.nvim for Neovim 0.13.

```zsh
ln -s ~/dotfiles/nvim ~/.config/nvim
```

- `init.lua` – loads options, keymaps, autocommands, then `lua/user/lazy.lua`
- `lua/user/plugins/*.lua` – plugin list (lazy.nvim specs)
- `lua/user/<name>.lua` – config for each plugin
- `lua/user/lsp/` – LSP (native `vim.lsp.config`, Mason installs servers)
- `lazy-lock.json` – exact plugin versions; commit it after updates

How to update everything: see [UPDATING.md](UPDATING.md).
