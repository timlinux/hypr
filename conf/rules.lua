-- Gromit-MPX on-screen drawing overlay in its own special workspace
hl.workspace_rule({
  workspace = "special:gromit",
  gaps_in = 0,
  gaps_out = 0,
})

hl.on("workspace.created", function(ws)
  if ws.name == "special:gromit" and ws.is_empty then
    hl.exec_cmd("gromit-mpx -a", { workspace = ws.addressable_name .. " silent" })
  end
end)

hl.window_rule({
  name = "gromit-mpx",
  match = { class = "^(Gromit-mpx)$" },
  no_blur = true,
  opacity = "1 override 1 override",
  no_shadow = true,
  fullscreen_state = "0 2",
  size = "100% 100%",
})
