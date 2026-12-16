-- See https://wiki.hypr.land/Configuring/Basics/Autostart/
-- Catatan: mako aktif otomatis via D-Bus on-demand (hemat RAM saat belum ada notifikasi)
hl.on("hyprland.start", function()
    hl.exec_cmd("waybar")
    hl.exec_cmd("hyprpaper")
    hl.exec_cmd("hyprsunset")
    hl.exec_cmd("hypridle")

    -- Clipboard history (ringan, hanya ~2 MB per watcher)
    hl.exec_cmd("wl-paste --type text --watch cliphist store")
    hl.exec_cmd("wl-paste --type image --watch cliphist store")

    -- Automount & notifikasi USB tanpa GTK tray icon (status tampil di Waybar custom/devices)
    hl.exec_cmd("udiskie --no-tray --notify")

    -- Peringatan baterai rendah
    hl.exec_cmd("batsignal -w 30 -f 100")

    -- Dinonaktifkan untuk hemat ~40-60 MB RAM (Waybar sudah punya modul network + nmtui):
    -- hl.exec_cmd("nm-applet --indicator")
end)
