
-- AUTOMATIC MONITOR SWITCHING
-- Hyprland 0.57.2

local EXTERNAL = "HDMI-A-1"
local INTERNAL = "eDP-1"

-- EXTERNAL DISPLAY
local function activate_external()

    hl.monitor({
        output   = EXTERNAL,
        mode     = "1920x1200@60.0",
        position = "0x0",
        scale    = 1.0,
        bitdepth = 10,
        disabled = false,
    })

    hl.monitor({
        output   = INTERNAL,
        disabled = true,
    })

    hl.print("Monitor: External display activated")
end

-- LAPTOP DISPLAY
local function activate_internal()

    hl.monitor({
        output   = INTERNAL,
        mode     = "1920x1200@60.0",
        position = "0x0",
        scale    = 1.0,
        bitdepth = 10,
        disabled = false,
    })

    hl.print("Monitor: Laptop display activated")
end

-- INITIAL DETECTION
local function configure_monitors()

    local monitors = hl.get_monitors({ all = true })

    for _, monitor in ipairs(monitors) do
        if monitor.name == EXTERNAL then
            activate_external()
            return
        end
    end

    activate_internal()
end

-- INITIAL STARTUP
hl.on("hyprland.start", configure_monitors)

-- LIVE CONNECTION EVENTS
hl.on("monitor.added", function(monitor)
    if monitor.name == EXTERNAL then
        activate_external()
    end
end)

hl.on("monitor.removed", function(monitor)
    if monitor.name == EXTERNAL then
        activate_internal()
    end
end)

