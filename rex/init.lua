-- ~/.config/rex/init.lua
-- Mirrors ~/dotfiles/tmux/.tmux.conf (prefix C-s).
-- After editing: rex config check && rex config reload

-- prefix twice sends ctrl+s to the program
rex.bind("ctrl+s>ctrl+s", "pane.send_key", { key = "ctrl+s" })

-- splits: prefix \  and  prefix -
rex.bind("ctrl+s>\\", "pane.split.right")
rex.bind("ctrl+s>-",  "pane.split.down")

-- zoom: prefix Enter (tmux: resize-pane -Z)
rex.bind("ctrl+s>enter", "pane.zoom")

-- tabs / sessions
rex.bind("ctrl+s>c", "client.tab.new")
rex.bind("ctrl+s>x", "pane.close")
rex.bind("ctrl+s>s", "session.switch")

-- C-h/j/k/l without prefix (tmux: bind -n)
rex.bind("ctrl+h", "pane.focus.left")
rex.bind("ctrl+j", "pane.focus.down")
rex.bind("ctrl+k", "pane.focus.up")
rex.bind("ctrl+l", "pane.focus.right")

-- resize mode: prefix r, then arrows, Escape to leave
rex.mode("resize", { exclusive = true })
rex.bind("ctrl+s>r", "client.mode.enter", { name = "resize" })
rex.bind("resize/left",  "pane.resize", { direction = "left",  amount = 5 })
rex.bind("resize/right", "pane.resize", { direction = "right", amount = 5 })
rex.bind("resize/up",    "pane.resize", { direction = "up",    amount = 5 })
rex.bind("resize/down",  "pane.resize", { direction = "down",  amount = 5 })

-- rename helper: asks for a name, then renames the session or tab.
-- Tries the Lua API first, falls back to the rex CLI.
local function rex_cli()
  local dir = os.getenv and os.getenv("REX_BIN_DIR")
  if dir and dir ~= "" then return dir .. "/rex" end
  return "rex"
end

local function rename(ctx, what)
  local name = rex.ui.input{ title = "Rename " .. what, confirm = "Rename" }
  if not name or name == "" then return end
  if what == "session" then
    local ok = rex.session and rex.session.set_label
      and pcall(rex.session.set_label, { session_id = ctx.session_id, label = name })
    if not ok then
      rex.exec({ rex_cli(), "session", "rename", ctx.session_id, name })
    end
  else -- tab / window
    -- with no target, the CLI renames the tab that holds REX_BLOCK
    rex.exec({ rex_cli(), "window", "rename", name }, { env = { REX_BLOCK = ctx.block_id } })
  end
end

-- the "prefix F" menu (tmux-fzf replacement)
rex.action{
  name  = "pane_menu",
  title = "Pane & Window Menu",
  run   = function(ctx, args)
    local choice = rex.ui.pick{
      title = "Rex",
      items = {
        { id = "pane.split.right",     title = "Split right" },
        { id = "pane.split.down",      title = "Split down" },
        { id = "client.tab.new",       title = "New tab (window)" },
        { id = "session.new",          title = "New session" },
        { id = "session.switch",       title = "Switch session" },
        { id = "pane.zoom",            title = "Zoom pane" },
        { id = "pane.move_to_new_tab", title = "Break pane to new tab" },
        { id = "pane.balance",         title = "Balance splits" },
        { id = "rename_session",       title = "Rename session" },
        { id = "rename_tab",           title = "Rename tab (window)" },
        { id = "pane.close",           title = "Close pane" },
      },
    }
    if choice == "rename_session" then
      rename(ctx, "session")
    elseif choice == "rename_tab" then
      rename(ctx, "tab")
    elseif choice then
      rex.client.queue(choice)
    end
  end,
}
rex.bind("ctrl+s>shift+f", "pane_menu")
