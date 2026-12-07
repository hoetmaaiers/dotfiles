-- Navigate between panes with Vim-style directions.
rex.bind("ctrl+h", "pane.focus", { direction = "left", wrap = false })
rex.bind("ctrl+j", "pane.focus", { direction = "down", wrap = false })
rex.bind("ctrl+k", "pane.focus", { direction = "up", wrap = false })
rex.bind("ctrl+l", "pane.focus", { direction = "right", wrap = false })

-- Move panes and create splits using the same directions.
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
  rex.bind("ctrl+shift+" .. key, "pane.move", { direction = direction })
  rex.bind("cmd+shift+" .. key, "pane.split", { direction = direction })
  rex.bind("resize/" .. key, "pane.resize", { direction = direction })
end

rex.bind("cmd+e", "pane.zoom")
rex.bind("cmd+shift+=", "pane.balance")

-- Resize with H/J/K/L after Cmd+R; Escape leaves the mode.
rex.mode("resize", { exclusive = true })
rex.bind("cmd+r", "client.mode.enter", { name = "resize" })

-- hpc-attach: inspect, watch, stop and replace Slurm allocations from the palette.
local rex_dir = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS"

-- The Rex server's PATH lacks rex and cargo; hpc-attach shells out to rex.
local function hpc(args)
  local argv = { "/bin/sh", "-c",
    'PATH="$1:$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"; shift; exec hpc-attach "$@"',
    "hpc-attach", rex_dir }
  for _, a in ipairs(args) do argv[#argv + 1] = a end
  local proc, err = rex.exec.start(argv)
  if not proc then error("hpc: could not start hpc-attach: " .. tostring(err)) end
  local res = proc:wait()
  if not res.ok then error("hpc: hpc-attach failed: " .. tostring(res.stderr)) end
  return res
end

local function hpc_status()
  local res = hpc({ "status", "--json" })
  local ok, rows = pcall(rex.json.decode, res.stdout or "")
  if not ok or type(rows) ~= "table" then
    error("hpc: unexpected status output: " .. tostring(res.stdout))
  end
  return rows
end

local function hpc_profiles()
  local seen, items = {}, {}
  for _, row in ipairs(hpc_status()) do
    local profile = row.profile
    if profile and not seen[profile] then
      seen[profile] = true
      items[#items + 1] = profile
    end
  end
  return items
end

local function hpc_seconds_left(value)
  if type(value) ~= "string" then return nil end
  local days, time = value:match("^(%d+)%-(.+)$")
  time = time or value
  local hours, minutes, seconds = time:match("^(%d+):(%d%d):(%d%d)$")
  if not hours then
    minutes, seconds = time:match("^(%d+):(%d%d)$")
    hours = 0
  end
  if not minutes then return nil end
  return (tonumber(days) or 0) * 86400 + tonumber(hours) * 3600
    + tonumber(minutes) * 60 + tonumber(seconds)
end

-- Notify once per threshold when a running allocation is nearly out of wall time.
local hpc_warned = {}
local function hpc_check_wall_time()
  for _, row in ipairs(hpc_status()) do
    local left = hpc_seconds_left(row.time_left)
    if row.state == "RUNNING" and row.job and left then
      for _, minutes in ipairs({ 15, 60 }) do
        local key = row.job .. ":" .. minutes
        if left < minutes * 60 and not hpc_warned[key] then
          hpc_warned[key] = true
          if minutes == 15 then hpc_warned[row.job .. ":60"] = true end
          local name = row.profile or tostring(row.job)
          local msg = string.format("%s: %d min of wall time left", name, math.ceil(left / 60))
          rex.exec.start({ "/usr/bin/osascript", "-e",
            'on run argv\n  display notification item 1 of argv with title "hpc-attach"\nend run', msg })
          break
        end
      end
    end
  end
end
rex.action({
  name = "hpc_check_wall_time",
  title = "HPC: check wall time now",
  run = hpc_check_wall_time,
})

local function hpc_pick_profile(title)
  local items = hpc_profiles()
  if #items == 0 then error("hpc: no managed profiles found") end
  local choice = rex.ui.pick({ title = title, items = items })
  if type(choice) == "table" then
    choice = choice.value or choice.item or choice[1]
  end
  return choice
end

local function hpc_run_in_tab(label, args)
  local cmd = { "/bin/sh", "-c",
    'PATH="$1:$HOME/.cargo/bin:/opt/homebrew/bin:/usr/local/bin:$PATH"; shift; ' ..
    'if [ "$1" = "--palette-watch" ]; then shift; while :; do printf "\\033[H\\033[2J"; hpc-attach "$@" || exit $?; sleep 10; done; ' ..
    'else exec hpc-attach "$@"; fi', "hpc-attach", rex_dir }
  for _, a in ipairs(args) do cmd[#cmd + 1] = a end
  local rex_bin = os.getenv("HOME") .. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"
  local argv = { rex_bin, "run" }
  if rex.session_id then
    argv[#argv + 1] = "-s"
    argv[#argv + 1] = rex.session_id
  end
  for _, a in ipairs({ "--keep-open", "--shell=none", "--label", label, "--" }) do argv[#argv + 1] = a end
  for _, a in ipairs(cmd) do argv[#argv + 1] = a end
  local proc, err = rex.exec.start(argv)
  if not proc then error("hpc: could not start rex run: " .. tostring(err)) end
  local res = proc:wait()
  if not res.ok then error("hpc: rex run failed: " .. tostring(res.stderr)) end
end

rex.action({
  name = "hpc_watch",
  title = "HPC: watch allocations",
  run = function()
    hpc_run_in_tab("hpc-status", { "--palette-watch", "status" })
  end,
})

rex.action({
  name = "hpc_stop",
  title = "HPC: stop allocation",
  run = function()
    local profile = hpc_pick_profile("Stop which allocation?")
    if profile then hpc_run_in_tab("hpc-stop", { "stop", profile }) end
  end,
})

rex.action({
  name = "hpc_list",
  title = "HPC: list allocations",
  run = function()
    hpc_run_in_tab("hpc-list", { "list" })
  end,
})

rex.action({
  name = "hpc_replace",
  title = "HPC: replace allocation (new wall time)",
  run = function()
    local profile = hpc_pick_profile("Replace which allocation? Running work is lost.")
    if profile then hpc_run_in_tab("hpc-replace", { profile, "--replace" }) end
  end,
})
