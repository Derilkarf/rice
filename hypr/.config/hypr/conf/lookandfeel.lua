-- Refer to https://wiki.hypr.land/Configuring/Basics/Variables/

-- Muat warna border dinamis dari Wallust (fallback aman bila cache belum ada)
local ok, wallust = pcall(dofile, "/home/derilkarf/.cache/wallust/hypr-colors.lua")
local col = (ok and type(wallust) == "table") and wallust or {
    active_1 = "rgba(C393B9ee)",
    active_2 = "rgba(A8A2D2ee)",
    inactive = "rgba(221f3388)",
}

hl.config({
    general = {
        gaps_in          = 5,
        gaps_out         = 10, -- Lebih ringkas untuk ruang layar laptop
        border_size      = 2,
        resize_on_border = true,
        allow_tearing    = true,
        layout           = "dwindle",

        col = {
            active_border   = { colors = { col.active_1, col.active_2 }, angle = 45 },
            inactive_border = col.inactive,
        },
    },

    decoration = {
        rounding       = 10,
        rounding_power = 2,

        active_opacity     = 0.96,
        inactive_opacity   = 0.88,
        fullscreen_opacity = 1.0,

        shadow = {
            enabled      = true,
            range        = 10,
            render_power = 3,
            color        = "rgba(0d0818aa)",
        },

        blur = {
            enabled           = true,
            size              = 5,
            passes            = 2,
            new_optimizations = true,  -- Cache blur untuk hemat GPU & baterai
            ignore_opacity    = true,
            xray              = true,  -- Window floating ambil blur wallpaper langsung (hemat iGPU)
            popups            = false, -- Hindari blur berat pada tooltip/menu kecil
            noise             = 0.0117,
            contrast          = 0.9,
            vibrancy          = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },

    dwindle = {
        preserve_split = true,
        smart_split    = true,
    },

    master = {
        new_status = "master",
    },

    scrolling = {
        fullscreen_on_one_column = true,
    },

    misc = {
        force_default_wallpaper      = 0,
        disable_hyprland_logo        = true,
        disable_splash_rendering     = true,
        vrr                          = 2,     -- VRR hanya saat fullscreen (jika monitor mendukung)
        animate_manual_resizes       = false, -- Hindari lonjakan GPU saat resize manual
        animate_mouse_windowdragging = false, -- Drag window lebih responsif & ringan
        mouse_move_enables_dpms      = true,
        key_press_enables_dpms       = true,
        render_unfocused_fps         = 15,    -- Hemat GPU/baterai untuk window tidak fokus
    },

    render = {
        direct_scanout = 2, -- Bypass compositor untuk game/video fullscreen
    },

    cursor = {
        inactive_timeout = 5,
    },

    debug = {
        vfr = true, -- Variable Frame Rate: berhenti redraw saat idle (hemat daya AMD iGPU)
    },

    ecosystem = {
        no_update_news  = true,
        no_donation_nag = true,
    },

    -- Mencegah app XWayland (misal Steam) ngeblur di fractional scaling
    xwayland = {
        force_zero_scaling = true,
    },
})

-- Curves & Springs (https://wiki.hypr.land/Configuring/Advanced-and-Cool/Animations/)
hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1},    {0.32, 1}  } })
hl.curve("almostLinear", { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}  } })
hl.curve("quick",        { type = "bezier", points = { {0.15, 0},    {0.1, 1}   } })
hl.curve("easy",         { type = "spring", mass = 1, stiffness = 280, dampening = 26 })

-- Animations (lebih snappy & singkat agar durasi render GPU lebih hemat)
hl.animation({ leaf = "global",        enabled = true, speed = 8,   bezier = "easeOutQuint" })
hl.animation({ leaf = "border",        enabled = true, speed = 4,   bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true, speed = 4,   spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true, speed = 3.5, spring = "easy",         style = "popin 88%" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 2,   bezier = "quick",        style = "popin 88%" })
hl.animation({ leaf = "fadeIn",        enabled = true, speed = 2,   bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true, speed = 1.8, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true, speed = 2.5, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true, speed = 3.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true, speed = 3.5, bezier = "easeOutQuint", style = "popin 92%" })
hl.animation({ leaf = "layersOut",     enabled = true, speed = 2.5, bezier = "quick",        style = "popin 92%" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true, speed = 2.5, bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeLayersOut", enabled = true, speed = 2,   bezier = "quick" })
hl.animation({ leaf = "workspaces",    enabled = true, speed = 4,   bezier = "easeOutQuint", style = "slidefade 12%" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 4,   bezier = "easeOutQuint", style = "slidefade 12%" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 4,   bezier = "easeOutQuint", style = "slidefade 12%" })
