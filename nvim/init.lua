-- Entry point. Options and keymaps load first (mapleader must be set
-- before lazy.nvim), then lazy.nvim installs and loads all plugins
-- from lua/user/plugins/*.lua.
require "user.options"
require "user.keymaps"
require "user.autocommands"
require "user.lazy"
