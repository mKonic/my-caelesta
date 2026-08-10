-- Custom general/misc overrides (merged on top of hyprland/general.lua).

-- Keep windows carrying the `renderunfocused` window rule drawing while hidden, so
-- winshot (~/dev/c/winshot) can capture a live off-screen frame instead of a frozen
-- one. Only affects windows with that rule (e.g. the Ladle engine, see custom/rules.lua).
hl.config({ misc = { render_unfocused_fps = 30 } })
