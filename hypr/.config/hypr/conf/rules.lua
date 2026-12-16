-- See https://wiki.hypr.land/Configuring/Basics/Window-Rules/
-- and https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/

hl.window_rule({
    name           = "suppress-maximize-events",
    match          = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name     = "fix-xwayland-drags",
    match    = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

-- Smart gaps: penuh bersih tanpa border/rounding/shadow saat 1 window atau fullscreen
hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0, no_border = true, no_rounding = true, no_shadow = true })
hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0, no_border = true, no_rounding = true, no_shadow = true })

-- Hilangkan shadow pada window tiling agar iGPU hanya render shadow untuk window floating
hl.window_rule({
    name      = "no-shadow-tiled",
    match     = { float = false },
    no_shadow = true,
})

-- Kitty mengelola opacity sendiri (0.85) agar tidak double-compounding dengan inactive_opacity
hl.window_rule({
    name    = "kitty-opacity",
    match   = { class = "kitty" },
    opacity = "1.0 0.94",
})

-- Popup aplikasi dari Waybar (rmpc, nmtui, pavucontrol)
hl.window_rule({
    name  = "rmpc-popup",
    match = { class = "rmpc-popup" },
    float = true,
    size  = "640 380",
    move  = "12 48",
})

hl.window_rule({
    name   = "nmtui-popup",
    match  = { class = "nmtui-popup" },
    float  = true,
    size   = "640 460",
    center = true,
})

hl.window_rule({
    name   = "pavucontrol-float",
    match  = { class = "^(org\\.pulseaudio\\.pavucontrol|pavucontrol)$" },
    float  = true,
    size   = "740 480",
    center = true,
})

-- Memastikan pop-up password admin (KDE Polkit) tidak merusak layout tiling
hl.window_rule({
    name   = "polkit-kde-float",
    match  = { class = "polkit-kde-authentication-agent-1" },
    float  = true,
    center = true,
})

-- Steam: cegah dropdown merusak tiling & buat Friend List mengambang
hl.window_rule({
    name     = "steam-menus",
    match    = { class = "steam", title = "^$" },
    float    = true,
    no_focus = true,
})

hl.window_rule({
    name  = "steam-friends",
    match = { class = "steam", title = "Friend List" },
    float = true,
    size  = "400 600",
})

-- Layer rules: frosted glass konsisten & hindari artefak animasi slurp pada screenshot
hl.layer_rule({
    name    = "no-anim-slurp",
    match   = { namespace = "selection" },
    no_anim = true,
})

hl.layer_rule({
    name         = "blur-waybar",
    match        = { namespace = "waybar" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "blur-rofi",
    match        = { namespace = "rofi" },
    blur         = true,
    ignore_alpha = 0.2,
    dim_around   = true,
})

hl.layer_rule({
    name         = "blur-notifications",
    match        = { namespace = "notifications" },
    blur         = true,
    ignore_alpha = 0.2,
})

hl.layer_rule({
    name         = "blur-logout",
    match        = { namespace = "logout_dialog" },
    blur         = true,
    ignore_alpha = 0.2,
})
