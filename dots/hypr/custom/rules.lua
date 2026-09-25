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

-- Immortal Cultivator (~/dev/cpp/ImmortalCultivator): SDL3 native-Wayland window, app_id
-- "ImmortalCultivator". Two shapes, told apart by title.
--
-- The widget is the product: a cultivator parked in the bottom-right corner. Everything
-- about its placement is the compositor's job rather than the app's -- float + pin so it
-- rides every workspace, move to the bottom-right with a margin, and strip the border,
-- shadow and rounding so nothing frames it. no_focus keeps it out of the focus cycle;
-- the app additionally sets an empty Wayland input region, so clicks pass straight
-- through to whatever is underneath. It renders with a transparent swapchain, so
-- opaque/blur must stay off or the compositor would paint a box behind it.
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, float = true })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, pin = true })
-- Field names are snake_case negatives: no_focus, not the legacy "nofocus", and not a
-- positive "focus = false" either. Verified against the strings in the Hyprland binary.
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, no_focus  = true })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, no_shadow = true })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, no_blur   = true })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, rounding = 0 })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, border_size = 0 })
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" }, opaque = false })
-- No size rule on purpose: the app picks its own dimensions to keep the HUD text legible,
-- and a rule here would silently override that. The move expression reads window_w/window_h
-- so the corner anchoring follows whatever size the app chose.
-- move is a single "x y" expression string using monitor_w/monitor_h and window_w/window_h.
-- The percentage form ("100%-w-24") is legacy-parser syntax: the Lua schema accepts it
-- without complaint and then does nothing, which is why the widget sat in the middle of
-- the screen looking correct in every other respect.
hl.window_rule({ match = { title = "^Immortal Cultivator Widget$" },
                 move = "monitor_w-window_w-24 monitor_h-window_h-24" })

-- The development window: full screen on ws 4 for the aura grid and promotional stills.
-- Same treatment as Ladle -- silent so it never steals focus, render_unfocused so it keeps
-- drawing (and keeps answering the compositor's ping) while parked off-screen.
hl.window_rule({ match = { title = "^Immortal Cultivator$" }, workspace  = "4 silent" })
hl.window_rule({ match = { title = "^Immortal Cultivator$" }, fullscreen = true })
hl.window_rule({ match = { title = "^Immortal Cultivator$" }, render_unfocused = true })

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


hl.window_rule({ match = { title = "^Genshin Impact$" }, workspace  = "4 silent" })
hl.window_rule({ match = { title = "^Genshin Impact$" }, render_unfocused = true })
hl.window_rule({ match = { title = "^Genshin Impact$" }, fullscreen = true })


hl.window_rule({ match = { title = "^An Anime Game Launcher$" }, workspace  = "4 silent" })
hl.window_rule({ match = { title = "^An Anime Game Launcher$" }, render_unfocused = true })


hl.window_rule({ match = { title = "^Steam$" }, workspace  = "4 silent" })
hl.window_rule({ match = { title = "^Steam$" }, render_unfocused = true })

hl.window_rule({ match = { title = "^Red Dead Redemption 2$" }, workspace  = "4 silent" })
hl.window_rule({ match = { title = "^Red Dead Redemption 2$" }, render_unfocused = true })
hl.window_rule({ match = { title = "^Red Dead Redemption 2$" }, fullscreen = true })