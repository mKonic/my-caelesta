-- ######## Custom window rules ########

-- tOS dev VM (`make run` in ~/dev/os/tOS): QEMU's GTK/Wayland window has app_id
-- "qemu" (the hyprland/rules.lua float rule only matches "qemu-system-.*", i.e.
-- Android AVD launches, so it never catches this). Left to tile, the window opens
-- shrunk to its column (e.g. 908x513); tOS's virtio-gpu driver senses that size at
-- boot and locks the scanout to it, so Ctrl+F then stretches the small framebuffer
-- to fill the monitor. Forcing the window fullscreen on ws 4 gives the guest the
-- full 1920x1080 monitor at boot -> a clean 1:1 image with no stretch.
hl.window_rule({ match = { class = "^qemu$" }, workspace  = "4" })
hl.window_rule({ match = { class = "^qemu$" }, fullscreen = true })

-- CurseForge app (Electron; class is exactly "CurseForge") -> always workspace 3.
hl.window_rule({ match = { class = "^CurseForge$" }, workspace = "3" })

-- Minecraft game window -> always workspace 4, fullscreen.
-- Launched via CurseForge it runs under XWayland; LWJGL/GLFW sets WM_CLASS to
-- "Minecraft* <version>" (e.g. "Minecraft* 26.1.2"), so anchor the start only.
hl.window_rule({ match = { class = "^Minecraft" }, workspace  = "4" })
hl.window_rule({ match = { class = "^Minecraft" }, fullscreen = true })
