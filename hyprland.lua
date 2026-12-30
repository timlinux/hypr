local conf_dir = os.getenv("HOME") .. "/.config/hypr/conf/"

local modules = {
  "monitors",
  "autostart",
  "appearance",
  "rules",
  "plugins",
  "keybinds",
}

for _, mod_name in ipairs(modules) do
  dofile(conf_dir .. mod_name .. ".lua")
end
