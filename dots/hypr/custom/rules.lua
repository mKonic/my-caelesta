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

-- VisualCpp dev app (~/dev/cpp/visualcpp): GLFW/XWayland window. The app-shell
-- names its window after the app, so GLFW sets WM_CLASS to "VisualCpp". Left to
-- tile it opens shrunk in its column; route it to ws 4 fullscreen for a clean,
-- full-monitor view (same treatment as the tOS VM and Minecraft above).
hl.window_rule({ match = { class = "^VisualCpp$" }, workspace  = "4" })
hl.window_rule({ match = { class = "^VisualCpp$" }, fullscreen = true })

-- Ladle game engine (~/dev/cpp/ladle): GLFW/XWayland window with a fixed WM_CLASS
-- "Ladle" (set via GLFW_X11_CLASS_NAME). Route it to ws 4 fullscreen for a clean,
-- full-monitor view. **silent** so it spawns in the background without stealing focus
-- (non-disruptive while sharing the machine), and **renderunfocused** so it keeps
-- drawing while hidden -> winshot (~/dev/c/winshot) can capture a live frame off-screen.
-- Pairs with misc:render_unfocused_fps in custom/general.lua.
hl.window_rule({ match = { class = "^Ladle$" }, workspace  = "4 silent" })
hl.window_rule({ match = { class = "^Ladle$" }, fullscreen = true })
hl.window_rule({ match = { class = "^Ladle$" }, render_unfocused = true })

-- Mem Manager desktop client (~/dev/cpp/mem-manager): SDL2 native-Wayland window,
-- app_id "mm-gui" (SDL_HINT_APP_NAME). Identical treatment to Ladle above -- ws 4
-- **silent** so it spawns without stealing focus, fullscreen so it is not squished
-- into a tiling column, and render_unfocused so winshot can grab a live frame while
-- it stays off-screen. Pairs with misc:render_unfocused_fps in custom/general.lua.
hl.window_rule({ match = { class = "^mm-gui$" }, workspace  = "4 silent" })
hl.window_rule({ match = { class = "^mm-gui$" }, fullscreen = true })
hl.window_rule({ match = { class = "^mm-gui$" }, render_unfocused = true })

-- Android
hl.window_rule({ match = { class = "^Waydroid$" }, workspace  = "4 silent" })
hl.window_rule({ match = { class = "^Waydroid$" }, fullscreen = true })
hl.window_rule({ match = { class = "^Waydroid$" }, render_unfocused = true })

hl.window_rule({ match = { class = "^scrcpy$" }, workspace  = "4 silent" })
hl.window_rule({ match = { class = "^scrcpy$" }, fullscreen = true })
hl.window_rule({ match = { class = "^scrcpy$" }, render_unfocused = true })