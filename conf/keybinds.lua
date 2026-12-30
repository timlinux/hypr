local mod = "SUPER"
local terminal = "foot"

local function local_workspace_offset()
  return (hl.get_active_monitor().name ~= "eDP-1") and 10 or 0
end

-- ── Overview & Session ──
hl.bind("SUPER_L", function()
  hl.dispatch(hl.dsp.event("hyprglance overview"))
end, { release = true })
hl.bind(mod .. " + SHIFT + Escape", hl.dsp.exit())
hl.bind(mod .. " + CTRL + q", hl.dsp.exit())

-- ── Apps & Utilities ──
hl.bind(mod .. " + Space", hl.dsp.exec_cmd("fuzzel"))
hl.bind(mod .. " + SHIFT + Space", hl.dsp.exec_cmd("hyprland-run"))
hl.bind(mod .. " + Return", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + T", hl.dsp.exec_cmd(terminal))
hl.bind(mod .. " + F", hl.dsp.exec_cmd(terminal .. " -e yazi"))
hl.bind(mod .. " + V", hl.dsp.exec_cmd("cliphist list | fuzzel --dmenu | cliphist decode | wl-copy"))
hl.bind(mod .. " + W", hl.dsp.exec_cmd("~/.config/hypr/scripts/change-wallpaper.sh"))
hl.bind(mod .. " + D", hl.dsp.exec_cmd("gromit-mpx -v"))

hl.bind("CTRL + 2", hl.dsp.exec_cmd("emoji-picker"))
hl.bind("CTRL + 3", hl.dsp.exec_cmd("keybind-cheatsheet"))
hl.bind("CTRL + 4", hl.dsp.exec_cmd("hyprshot -o /home/tjarra/Pictures/Screenshots -s -z -m region -- satty"))
hl.bind("CTRL + 5", hl.dsp.exec_cmd("record-gif-toggle"))
hl.bind("CTRL + 6", hl.dsp.exec_cmd("wshowkeys-toggle"))
hl.bind("CTRL + 7", hl.dsp.exec_cmd("find-cursor"))

-- ── Blur Mode Toggle (Super + B) ──
local blur_modes = {
  { name = "Static Frosted (Battery Saver)", enabled = true, variant = "kawase" },
  { name = "Aurora (Animated)", enabled = true, variant = "aurora" },
  { name = "Rain Drops (Animated)", enabled = true, variant = "drops" },
  { name = "Blur Off (Max Battery)", enabled = false, variant = "kawase" },
}
local current_blur_idx = 1

hl.bind(mod .. " + B", function()
  current_blur_idx = (current_blur_idx % #blur_modes) + 1
  local mode = blur_modes[current_blur_idx]

  hl.config({
    decoration = {
      blur = {
        enabled = mode.enabled,
        variant = mode.variant,
      },
    },
  })

  os.execute(string.format('notify-send -t 1500 -a "Hyprland" "Blur Mode" "%s" &', mode.name))
end)

-- ── Window Cycling ──
hl.bind(mod .. " + Tab", hl.dsp.exec_cmd("~/.config/hypr/scripts/alt-tab.sh next workspace"))
hl.bind(mod .. " + SHIFT + Tab", hl.dsp.exec_cmd("~/.config/hypr/scripts/alt-tab.sh prev workspace"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd("~/.config/hypr/scripts/alt-tab.sh next all"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd("~/.config/hypr/scripts/alt-tab.sh prev all"))

-- ── Focus & Move (Direction / Monitor / Workspace) ──
for _, dir in ipairs({ "left", "right", "up", "down" }) do
  hl.bind(mod .. " + " .. dir, hl.dsp.focus({ direction = dir }))
  hl.bind(mod .. " + SHIFT + " .. dir, hl.dsp.window.move({ direction = dir }))
end

local mon_dirs = { left = "l", right = "r", up = "u", down = "d" }
for dir, short in pairs(mon_dirs) do
  hl.bind(mod .. " + ALT + " .. dir, hl.dsp.focus({ monitor = short }))
  hl.bind(mod .. " + SHIFT + ALT + " .. dir, hl.dsp.window.move({ monitor = short }))
end

hl.bind(mod .. " + CTRL + left", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + up", hl.dsp.focus({ workspace = "e-1" }))
hl.bind(mod .. " + CTRL + right", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mod .. " + CTRL + down", hl.dsp.focus({ workspace = "e+1" }))

hl.bind(mod .. " + SHIFT + CTRL + left", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mod .. " + SHIFT + CTRL + up", hl.dsp.window.move({ workspace = "e-1" }))
hl.bind(mod .. " + SHIFT + CTRL + right", hl.dsp.window.move({ workspace = "e+1" }))
hl.bind(mod .. " + SHIFT + CTRL + down", hl.dsp.window.move({ workspace = "e+1" }))

for i = 1, 10 do
  local key = i % 10
  hl.bind(mod .. " + " .. key, function()
    hl.dispatch(hl.dsp.focus({ workspace = local_workspace_offset() + i }))
  end)
  hl.bind(mod .. " + SHIFT + " .. key, function()
    hl.dispatch(hl.dsp.window.move({ workspace = local_workspace_offset() + i }))
  end)
end

-- ── Window & Layout Management ──
hl.bind(mod .. " + Q", hl.dsp.window.close())
hl.bind(mod .. " + M", hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" }))
hl.bind(mod .. " + F11", hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" }))
hl.bind(mod .. " + S", hl.dsp.group.toggle())
hl.bind(mod .. " + G", hl.dsp.window.float({ action = "toggle" }))
hl.bind(mod .. " + O", hl.dsp.layout("togglesplit"))

-- ── Submaps: Resize (Super + R) & Swap (Super + X) ──
hl.define_submap("resize", "reset", function()
  hl.bind("right", hl.dsp.window.resize({ x = 20, y = 0 }), { repeating = true })
  hl.bind("left", hl.dsp.window.resize({ x = -20, y = 0 }), { repeating = true })
  hl.bind("up", hl.dsp.window.resize({ x = 0, y = -20 }), { repeating = true })
  hl.bind("down", hl.dsp.window.resize({ x = 0, y = 20 }), { repeating = true })
  hl.bind("escape", hl.dsp.submap("reset"))
end)
hl.bind(mod .. " + R", hl.dsp.submap("resize"))
hl.bind(mod .. " + SHIFT + R", hl.dsp.submap("resize"))

hl.define_submap("swap", "reset", function()
  for _, dir in ipairs({ "left", "right", "up", "down" }) do
    hl.bind(dir, function()
      hl.dispatch(hl.dsp.window.swap({ direction = dir }))
      hl.dispatch(hl.dsp.submap("reset"))
    end)
  end
  hl.bind("escape", hl.dsp.submap("reset"))
end)
hl.bind(mod .. " + X", hl.dsp.submap("swap"))

-- ── Mouse Drag & Resize ──
hl.bind(mod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- ── Waybar Bottom Widgets: Show (Super + Down/.) & Hide (Super + Shift + Down/.) ──
hl.bind(mod .. " + period", hl.dsp.exec_cmd("pkill -SIGUSR2 waybar"))
hl.bind(mod .. " + SHIFT + period", hl.dsp.exec_cmd("pkill -SIGUSR1 waybar"))
