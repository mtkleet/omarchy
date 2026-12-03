-- Extra autostart processes.
-- o.launch_on_start("my-service")

local omarchyKeyboardLayoutNotifierHome = os.getenv("HOME") or ""
local omarchyKeyboardLayoutNotifierPath = os.getenv("OMARCHY_PATH") or (omarchyKeyboardLayoutNotifierHome .. "/.local/omarchy")

hl.on("hyprland.start", function()
    hl.exec_cmd(omarchyKeyboardLayoutNotifierPath .. "/bin/omarchy-keyboard-layout-notify")
end)
