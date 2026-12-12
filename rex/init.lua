-- Restore this exact bridge in the existing Rex pane.
local bridge_repo = "/Users/ryanwong/.agents/skills/orchestrate"
rex.set("resume.trust.orchestrate_pod_bridge", {
  command = { "Python", "integrations/rex-mac/supervisor.py" },
  flags = {
    ["-B"] = "drop",
    ["--node"] = { "drop", values = 1 },
    ["--pod-session"] = { "drop", values = 1 },
    ["--pod-host-id"] = { "drop", values = 1 },
    ["--startup-timeout"] = { "drop", values = 1 },
  },
  dir = bridge_repo,
  run = { "/bin/sh", bridge_repo .. "/integrations/rex-mac/run-pod-bridge.sh" },
  detect = true,
})

-- Align the Rex prefix table with this Mac's tmux setup.
-- The sole prefix is backtick. Normal macOS shortcuts and the session router
-- below are independent of the prefix table.
rex.bind("cmd+k", "com.superlogical.terminal.clear")
rex.bind("shift+cmd+k", "session.switch")
-- Move pane focus at the Rex layer, including when an agent owns terminal input.
rex.bind("ctrl+h", "pane.focus", { direction = "left" })
rex.bind("ctrl+j", "pane.focus", { direction = "down" })
rex.bind("ctrl+k", "pane.focus", { direction = "up" })
rex.bind("ctrl+l", "pane.focus", { direction = "right" })

local function prefix(key, action, args)
  if args then
    rex.bind("`>" .. key, action, args)
  else
    rex.bind("`>" .. key, action)
  end
end

-- Send literal keys to shells and nested tmux, without extra Rex prefixes.
prefix("`", "pane.send_key", { key = "`" })
prefix("ctrl+a", "pane.send_key", { key = "ctrl+a" })
prefix("ctrl+b", "pane.send_key", { key = "ctrl+b" })

-- Panes and layouts.
prefix("alt+-", "pane.split", { direction = "up" })
prefix("alt+shift+-", "pane.split", { direction = "left" })
for _, key in ipairs({ "-", "shift+'" }) do
  prefix(key, "pane.split", { direction = "down" })
end
for _, key in ipairs({ "shift+-", "shift+5", "\\" }) do
  prefix(key, "pane.split", { direction = "right" })
end
for _, spec in ipairs({
  { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" },
}) do
  local key, direction = spec[1], spec[2]
  prefix(key, "pane.focus", { direction = direction })
  prefix(direction, "pane.resize", { direction = direction, amount = 1 })
  rex.bind("alt+" .. direction, "pane.resize", { direction = direction, amount = 5 })
  rex.bind("ctrl+" .. direction, "pane.focus", { direction = direction })
  prefix("shift+" .. direction, "pane.move", { direction = direction })
end
prefix("o", "pane.focus_next")
prefix(";", "pane.focus_previous")
prefix("q", "pane.go_to")
for _, key in ipairs({ "shift+,", "shift+[" }) do
  prefix(key, "pane.move", { direction = "up" })
end
for _, key in ipairs({ "shift+.", "shift+]" }) do
  prefix(key, "pane.move", { direction = "down" })
end
prefix("z", "pane.zoom")
prefix("shift+=", "pane.zoom")
prefix("space", "pane.balance")
prefix("shift+1", "pane.move_to_new_tab")
prefix("shift+2", "pane.move_to_tab")
prefix("shift+t", "pane.rename")

-- Repeat is a mode entered through this same prefix, not another leader.
rex.mode("repeat", { exclusive = true })
prefix("shift+r", "client.mode.enter", { name = "repeat" })
for _, key in ipairs({ "enter", "escape" }) do
  rex.bind("repeat/" .. key, "client.mode.exit")
end
for _, spec in ipairs({
  { "h", "left" }, { "j", "down" }, { "k", "up" }, { "l", "right" },
}) do
  local key, direction = spec[1], spec[2]
  rex.bind("repeat/" .. key, "pane.focus", { direction = direction })
  rex.bind("repeat/" .. direction, "pane.focus", { direction = direction })
end
rex.bind("repeat/ctrl+h", "client.tab.previous")
rex.bind("repeat/ctrl+l", "client.tab.next")

-- Tabs (tmux windows) and sessions.
prefix("c", "client.tab.new")
prefix(",", "client.tab.rename")
prefix("ctrl+h", "client.tab.previous")
prefix("ctrl+l", "client.tab.next")
prefix("alt+p", "client.tab.previous")
prefix("alt+n", "client.tab.next")
prefix("ctrl+shift+h", "client.tab.move.backward")
prefix("ctrl+shift+l", "client.tab.move.forward")
for i = 1, 10 do
  prefix(tostring(i % 10), "client.tab.goto", { index = i })
end
prefix("ctrl+c", "session.new")
for _, key in ipairs({ "ctrl+f", "s", "w" }) do prefix(key, "session.switch") end
prefix("shift+tab", "session.previous")
prefix("shift+4", "session.rename")
prefix("e", "client.settings")
prefix("r", "client.config.reload")

-- Close only after explicit confirmation, just like tmux's x and &.
local function confirm(keys, mode, action)
  rex.mode(mode, { exclusive = true })
  for _, key in ipairs(keys) do
    prefix(key, "client.mode.enter", { name = mode, once = true })
  end
  rex.bind(mode .. "/y", action)
  for _, key in ipairs({ "n", "escape", "enter" }) do
    rex.bind(mode .. "/" .. key, "client.mode.exit")
  end
end
-- pane.close keeps the last pane in its tab. This confirmation is for the
-- exact pane; closing it may remove the tab, but never destroys the session.
local close_remote_pane = [==[
local sid = rex.args.sid
local bid = rex.args.bid
for _, host in ipairs({ "server", "pod" }) do
  local ok, endpoint = pcall(rex.server, host)
  if ok and endpoint then
    local listing = endpoint.call("session.list")
    for _, session in ipairs(listing and listing.sessions or {}) do
      if session.session_id == sid then
        local attached, attach_err = endpoint.call("session.attach", { session_id = sid })
        if attached == nil then error(attach_err, 0) end
        local closed, close_err = endpoint.call("block.close", {
          session_id = sid, block_id = bid, keep_last = false, undoable = true,
        })
        if closed == nil then error(close_err, 0) end
        return closed
      end
    end
  end
end
error("Could not locate the exact Rex session to close the pane", 0)
]==]

rex.action({
  name = "close_confirmed_pane",
  title = "Close Confirmed Pane, Including Last Pane",
  run = function(ctx)
    local sid, bid = ctx.session_id, ctx.block_id
    if type(sid) ~= "string" or not sid:match("^session:[0-9a-f%-]+$")
       or type(bid) ~= "string" or not bid:match("^block:[0-9a-f%-]+$") then
      error("No exact focused Rex pane to close", 0)
    end
    local listing, list_err = rex.call("session.list")
    if listing == nil then error(list_err, 0) end
    local context
    for _, session in ipairs(listing.sessions or {}) do
      context = context or session.session_id
      if session.session_id == sid then
        local closed, close_err = rex.call("block.close", {
          session_id = sid, block_id = bid, keep_last = false, undoable = true,
        })
        if closed == nil then error(close_err, 0) end
        return closed
      end
    end
    -- The Mac keymap can also be used while viewing an external Rex host.
    local cli = "/Users/ryanwong/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
    local argv = {
      "/usr/bin/env", "-u", "REX_SESSION", "-u", "REX_BLOCK",
      "-u", "REX_WINDOW", "-u", "REX_CLIENT", "-u", "REX_SERVER",
      "REX_AUTOSTART=0", cli, "--timeout", "3s", "do",
    }
    if context then
      argv[#argv+1] = "-s"
      argv[#argv+1] = context
    else
      argv[#argv+1] = "--all"
    end
    argv[#argv+1] = "-e"
    argv[#argv+1] = close_remote_pane
    argv[#argv+1] = "sid=" .. sid
    argv[#argv+1] = "bid=" .. bid
    local result, err = rex.exec(argv, { timeout = 12 })
    if result == nil then error(err, 0) end
    if not result.ok then error(result.stderr, 0) end
    return result.stdout
  end,
})
confirm({ "x" }, "close-pane-y-or-esc", "close_confirmed_pane")
confirm({ "shift+7", "shift+x" }, "close-tab-y-or-esc", "client.tab.close")
confirm({ "alt+x" }, "close-other-panes-y-or-esc", "pane.close_others")
confirm({ "alt+shift+x" }, "close-other-tabs-y-or-esc", "client.tab.close_others")
confirm({ "shift+d" }, "close-session-y-or-esc", "session.close")
prefix("alt+u", "session.undo_close")

-- Copy/paste and Rex layout extensions on the same prefix.
prefix("enter", "pane.copy_mode.enter")
prefix("[", "pane.copy_mode.enter")
prefix("]", "pane.paste")
prefix("b", "client.sidebar.toggle")
prefix("alt+f", "pane.float")
prefix("alt+shift+f", "pane.new_floating")
prefix("alt+z", "pane.minimize_floating")
prefix("alt+shift+z", "pane.minimize_all_floating")
prefix("alt+w", "client.tab.move_to_new_window")
prefix("alt+shift+h", "client.tab.move_to_previous_session")
prefix("alt+shift+l", "client.tab.move_to_next_session")

-- Number the connected Rex App's sessions by host, then by each host's live
-- session order. Do not retain server-specific session or client IDs.
local rex_cli = "/Users/ryanwong/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
local shortcut_router = "/Users/ryanwong/.agents/skills/orchestrate/integrations/rex-mac/session-shortcut-router.py"

-- A key action's callback does not carry the standalone CLI's remote host
-- context. Resolve/dispatch the remote portion from the Mac CLI process.
local session_selector = [==[
local index = rex.args.index
if type(index) ~= "number" or index < 1 or index > 9 or index % 1 ~= 0 then
  error("Session index must be an integer from 1 to 9")
end

local function call(endpoint, host, method, args)
  local result, err = endpoint.call(method, args)
  if result == nil then
    error(host .. ": " .. tostring(err))
  end
  return result
end

local remaining = index
for _, host in ipairs({ "Mac", "server", "pod" }) do
  local endpoint = host == "Mac" and rex or rex.server(host)
  local clients = call(endpoint, host, "client.list")
  local app = nil
  for _, client in ipairs(clients.clients or {}) do
    local info = client.info or {}
    if info.kind == "app" and info.platform == "macos" then
      if app ~= nil then error(host .. ": more than one Mac Rex app is connected") end
      app = client
    end
  end
  if app ~= nil then
    local attached = {}
    for _, id in ipairs(app.session_ids or {}) do attached[id] = true end
    local current = call(endpoint, host, "session.list")
    for _, session in ipairs(current.sessions or {}) do
      if attached[session.session_id] then
        if remaining == 1 then
          if not rex.args.dry_run and (host ~= "Mac" or not rex.args.keybinding) then
            call(endpoint, host, "client.perform", {
              client_id = app.client_id,
              session_id = session.session_id,
              action = "session.select",
              args = { session_id = session.session_id },
              origin = "key",
              timeout_ms = 2000,
            })
          end
          return { index = index, host = host, label = session.label,
                   session_id = session.session_id, found = true }
        end
        remaining = remaining - 1
      end
    end
  end
end
return { index = index, found = false }
]==]

for index = 1, 9 do
  local slot = index
  local action = "go_session_slot_" .. slot
  rex.action{
    name = action,
    title = "Go to Session Slot " .. slot .. " (Mac, server, pod)",
    run = function()
      local result, err = rex.exec({
        "/usr/bin/python3", "-B", shortcut_router, tostring(slot),
      }, { timeout = 12 })
      if result == nil then error(err, 0) end
      local attempted = result.stdout or ""
      if attempted:match('"router_unavailable"%s*:%s*true')
         or (not result.ok and (result.stderr or ""):match("can't open file")) then
        -- No cached target was dispatched. The original live lookup is safe.
        result, err = rex.exec({
          rex_cli, "--timeout", "3s", "do", "-e", session_selector,
          "--json", "index=" .. slot, "keybinding=true",
        }, { timeout = 10 })
      end
      if result == nil then error(err, 0) end
      if not result.ok then error(result.stderr, 0) end
      local output = result.stdout or ""
      if output:match('"router_error"%s*:') then error(output, 0) end
      if output:match('"host"%s*:%s*"Mac"') then
        -- Keep the same App-local dispatch used by the original Mac shortcuts.
        local session_id = output:match('"session_id"%s*:%s*"(session:[0-9a-f%-]+)"')
        if session_id == nil then error("No Mac session ID in the selector reply", 0) end
        rex.client.queue("session.select", { session_id = session_id })
      end
      return output
    end,
  }
  rex.bind("cmd+" .. slot, action)
  rex.bind("alt+cmd+" .. slot, "client.tab.goto", { index = slot })
end
