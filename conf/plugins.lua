local function find_plugin(so_name)
  local candidates = {
    os.getenv("HOME") .. "/.nix-profile/lib/" .. so_name,
    "/etc/profiles/per-user/" .. os.getenv("USER") .. "/lib/" .. so_name,
    "/run/current-system/sw/lib/" .. so_name,
  }
  for _, path in ipairs(candidates) do
    local f = io.open(path, "r")
    if f then
      f:close()
      return path
    end
  end

  local pname = so_name:gsub("^lib", ""):gsub("%.so$", "")
  local handle =
    io.popen("find /nix/store -maxdepth 1 -iname '*" .. pname .. "*' -type d 2>/dev/null | sort | tail -n1")
  if handle then
    local store_dir = handle:read("*l")
    handle:close()
    if store_dir and store_dir ~= "" then
      local path = store_dir .. "/lib/" .. so_name
      local f = io.open(path, "r")
      if f then
        f:close()
        return path
      end
    end
  end

  return nil
end

local dynamic_cursors_so = find_plugin("libhypr-dynamic-cursors.so")
if dynamic_cursors_so then
  hl.plugin.load(dynamic_cursors_so)
end

local state_file = os.getenv("HOME") .. "/.config/hypr/.dynamic-cursors-mode"

local function read_dynamic_cursors_mode()
  local f = io.open(state_file, "r")
  if not f then
    return "rotate"
  end
  local mode = f:read("*l")
  f:close()
  return (mode == "none") and "none" or "rotate"
end

if hl.plugin.dynamic_cursors then
  hl.config({
    plugin = {
      dynamic_cursors = {
        mode = read_dynamic_cursors_mode(),
      },
    },
  })
end

-- Toggle cursor rotation mode and reload (Ctrl + 8)
hl.bind("CTRL + 8", function()
  if not hl.plugin.dynamic_cursors then
    return
  end
  local new_mode = (read_dynamic_cursors_mode() == "rotate") and "none" or "rotate"
  local f = io.open(state_file, "w")
  if f then
    f:write(new_mode)
    f:close()
  end
  hl.dispatch(hl.dsp.reload_config())
end)
