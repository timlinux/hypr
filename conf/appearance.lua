hl.config({
  misc = {
    disable_hyprland_logo = true,
    disable_splash_rendering = true,
  },

  cursor = {
    enable_hyprcursor = false, -- Use plain Adwaita XCursor everywhere
  },

  general = {
    gaps_in = 4,
    gaps_out = 8,
    border_size = 2,
    col = {
      active_border = "rgba(c2c1ffee)",
      inactive_border = "rgba(47464faa)",
    },
    resize_on_border = true,
    allow_tearing = false,
    layout = "dwindle",
  },

  dwindle = {
    preserve_split = true,
  },

  decoration = {
    rounding = 16,
    active_opacity = 1.0,
    inactive_opacity = 0.88,

    wobble = {
      enabled = true,
      intensity = 1.6,
    },

    blur = {
      enabled = true,
      variant = "kawase", -- Static frosted glass at boot to save battery
      size = 6,
      passes = 1, -- Tuned for 2012 Intel HD 4000
      new_optimizations = true,
      xray = true,

      aurora = {
        color1 = "0x29F0A0FF",
        color2 = "0x7A4DFFFF",
        intensity = 0.35,
        speed = 0.8,
      },

      drops = {
        speed = 2.5,
      },
    },

    shadow = {
      enabled = true,
      range = 20,
      render_power = 3,
      color = 0xee1a1a1a,
    },
  },

  animations = {
    enabled = true,
  },
})

-- Curves & animations (true spring for workspaces/windows, crisp expo for borders/fade)
hl.curve("expo", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })
hl.curve("jellySpring", { type = "spring", mass = 1, stiffness = 140, damping = 8 })

hl.animation({ leaf = "windows", enabled = true, speed = 6, spring = "jellySpring", style = "popin 85%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 4, bezier = "expo", style = "popin 80%" })
hl.animation({ leaf = "border", enabled = true, speed = 8, bezier = "expo" })
hl.animation({ leaf = "fade", enabled = true, speed = 4, bezier = "expo" })
hl.animation({ leaf = "workspaces", enabled = true, speed = 1, spring = "jellySpring", style = "slide" })

-- Springy slide-up & bounce for layer surfaces (Waybar) + blur behind pills
hl.animation({ leaf = "layers", enabled = true, speed = 6, spring = "jellySpring", style = "slide bottom" })

hl.layer_rule({
  name = "waybar",
  match = { namespace = "^(waybar)$" },
  blur = true,
  ignore_alpha = 0.2,
})
