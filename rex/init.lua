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

-- floating scratch pane: one per session, centred.
--   prefix f      toggle it: show it (created on first use, in the current pane's
--                 directory), or minimize it when it has focus
--   alt+cmd+m     minimize it (built in; the shell keeps running)
local SCRATCH_LABEL  = "scratch"
local SCRATCH_FLAVOR = "com.superlogical.terminal.shell"
local SCRATCH_BOUNDS = { 0.1, 0.1, 0.8, 0.8 } -- x, y, w, h as fractions of the window

local scratch_prev = {} -- session_id -> pane to return to (cleared by config reload)

local function check(res, err, what)
  if res == nil and err ~= nil then error("scratch: " .. what .. ": " .. tostring(err)) end
  return res
end

local function list_blocks(sid)
  local res, err = rex.session.list_blocks{ session_id = sid }
  return check(res, err, "list_blocks").blocks or {}
end

local function find_block(blocks, pred)
  for _, b in ipairs(blocks) do if pred(b) then return b end end
end

local function current_cwd(ctx)
  if not ctx.block_id then return nil end
  local ok, res = pcall(rex.block.call, "com.superlogical.terminal", "pwd", { block_id = ctx.block_id })
  if ok and type(res) == "table" then return res.pwd end
end

-- list_blocks on this server has no layer_id, so find the block's floating
-- layer in session.view. Returns nil when the block is in the tiled layout.
local function find_layer_id(sid, block_id)
  local view = rex.session.view{ session_id = sid }
  if type(view) ~= "table" then return nil end
  for _, win in ipairs(view.windows or {}) do
    for _, layer in ipairs(win.layers or {}) do
      if layer.kind == "floating" then
        for _, b in ipairs(layer.blocks or {}) do
          if b.block_id == block_id then return layer.layer_id end
        end
      end
    end
  end
  return nil
end

-- place a detached scratch block beside the current pane, float it, focus it
local function float_here(sid, block_id, anchor_id)
  local res, err = rex.session.move_block{ session_id = sid, block_id = block_id, anchor_block_id = anchor_id }
  check(res, err, "move_block")
  res, err = rex.session.float_block{ session_id = sid, block_id = block_id, bounds = SCRATCH_BOUNDS }
  check(res, err, "float_block")
  rex.session.focus_block{ session_id = sid, block_id = block_id }
end

local function scratch_minimize(sid, scratch)
  if not (scratch and scratch.layer_id) then return end
  local res = rex.session.set_layer_state{ session_id = sid, layer_id = scratch.layer_id, state = "minimized" }
  if res and scratch_prev[sid] then
    pcall(rex.session.focus_block, { session_id = sid, block_id = scratch_prev[sid] })
  end
  return res
end

rex.action{
  name     = "scratch_show",
  title    = "Toggle Floating Scratch Pane",
  category = "Custom",
  keywords = "scratch float floating popup terminal",
  run = function(ctx, args)
    local sid = ctx.session_id
    local blocks  = list_blocks(sid)
    local scratch = find_block(blocks, function(b) return b.label == SCRATCH_LABEL end)
    local here    = find_block(blocks, function(b) return b.block_id == ctx.block_id end)
    if scratch and scratch.window_id and not scratch.layer_id then
      scratch.layer_id = find_layer_id(sid, scratch.block_id)
    end

    -- toggle: pressed inside the scratch pane, so minimize it
    -- (if it was put back into the tiles, minimizing fails and it floats again instead)
    if scratch and scratch.block_id == ctx.block_id and scratch_minimize(sid, scratch) then
      return
    end
    if not scratch or scratch.block_id ~= ctx.block_id then
      scratch_prev[sid] = ctx.block_id
    end

    -- first use in this session (or its shell exited): create it
    if not scratch then
      local res, err = rex.session.new_block{
        session_id = sid, flavor = SCRATCH_FLAVOR, label = SCRATCH_LABEL,
        options = { cwd = current_cwd(ctx) },
      }
      check(res, err, "new_block")
      return float_here(sid, res.block_id, ctx.block_id)
    end

    -- detached: bring it back here
    if scratch.placement == "detached" or not scratch.window_id then
      return float_here(sid, scratch.block_id, ctx.block_id)
    end

    -- it lives in another tab: move it to this one
    if here and here.window_id and scratch.window_id ~= here.window_id then
      check(rex.session.detach_block{ session_id = sid, block_id = scratch.block_id }, nil, "detach_block")
      return float_here(sid, scratch.block_id, ctx.block_id)
    end

    -- in this tab: restore (if minimized), raise and focus its floating layer
    local res = scratch.layer_id and rex.session.set_layer_state{
      session_id = sid, layer_id = scratch.layer_id, state = "normal", focus = true,
    }
    if not res then
      -- it was returned to the tiled layout: float it again
      local r, err = rex.session.float_block{ session_id = sid, block_id = scratch.block_id, bounds = SCRATCH_BOUNDS }
      local layer = (r == nil) and tostring(err):match("already in floating layer (layer:[%w%-]+)")
      if layer then
        r, err = rex.session.set_layer_state{ session_id = sid, layer_id = layer, state = "normal", focus = true }
        check(r, err, "set_layer_state")
      else
        check(r, err, "float_block")
        rex.session.focus_block{ session_id = sid, block_id = scratch.block_id }
      end
    end
  end,
}

rex.action{
  name     = "scratch_hide",
  title    = "Minimize Floating Scratch Pane",
  category = "Custom",
  keywords = "scratch float floating hide minimize",
  run = function(ctx, args)
    local sid = ctx.session_id
    local scratch = find_block(list_blocks(sid), function(b) return b.label == SCRATCH_LABEL end)
    if scratch and not scratch.layer_id then scratch.layer_id = find_layer_id(sid, scratch.block_id) end
    scratch_minimize(sid, scratch)
  end,
}

rex.bind("ctrl+s>f",   "scratch_show")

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
        { id = "scratch_show",         title = "Floating scratch pane: toggle" },
        { id = "scratch_hide",         title = "Floating scratch pane: minimize" },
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
