-- External LG ultrawide centered above laptop display (eDP-1)
hl.monitor({ output = "desc:LG Electronics LG HDR WFHD 0x0000943F", mode = "preferred", position = "0x0", scale = 1 })
hl.monitor({ output = "eDP-1", mode = "preferred", position = "256x1080", scale = 1 })
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = 1 })

-- 10 independent workspaces per monitor (1-10 on eDP-1, 11-20 on external)
for i = 1, 10 do
  hl.workspace_rule({ workspace = tostring(i), monitor = "eDP-1", persistent = true, default = (i == 1) })
  hl.workspace_rule({
    workspace = tostring(i + 10),
    monitor = "desc:LG Electronics LG HDR WFHD 0x0000943F",
    persistent = true,
    default = (i == 1),
  })
end
