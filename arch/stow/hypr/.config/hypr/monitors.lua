-- Monitor configuration
-- Run `hyprctl monitors` to inspect outputs on each machine.
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })

-- Example dual-4K desktop layout:
-- hl.env("GDK_SCALE", "1.75")
-- hl.monitor({ output = "DP-3", mode = "3840x2160@144", position = "0x0", scale = 1.666667 })
-- hl.monitor({ output = "DP-2", mode = "3840x2160@60", position = "auto-up", scale = 1.666667 })
-- for ws = 1, 10 do
--   hl.workspace_rule({ workspace = tostring(ws), monitor = ws <= 5 and "DP-3" or "DP-2" })
-- end
