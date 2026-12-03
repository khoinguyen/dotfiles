-- Hyprland 0.57+ Lua config, converted from the CachyOS hyprland.conf setup
-- (~/.config/hypr/config/*.conf, kept untouched for reference).
-- Wiki: https://wiki.hypr.land/configuring/

-- Main modifier is Super. Previously Hyper (Super+Alt+Shift+Ctrl); switched
-- 2026-12-03 because the current keyboard has no Hyper key.
local mainMod = "SUPER"

------------------
---- DEFAULTS ----  (was config/defaults.conf)
------------------

local filemanager = "krusader"
-- Toggle: closes an open wofi instead of stacking another.
local applauncher = "/home/khoinguyen/.local/bin/wofi-toggle"
local terminal    = "ghostty"
local idlehandler = "/home/khoinguyen/.local/bin/hypridle-supervisor"
local browser     = "firefox"
local shotRegion  = "grimblast --notify save area"
local shotWindow  = "grimblast --notify save active"
local shotScreen  = "grimblast --notify save output"

----------------
---- COLORS ----  (was config/colors.conf)
----------------

local c = {
    lgreen = "rgba(82dcccff)",
    mgreen = "rgba(00aa84ff)",
    dgreen = "rgba(007d6fff)",
    lblue  = "rgba(01ccffff)",
    mblue  = "rgba(182545ff)",
    dblue  = "rgba(111826ff)",
    white  = "rgba(ffffffff)",
    grey   = "rgba(ddddddff)",
    gray   = "rgba(798bb2ff)",
}

--------------------------------
---- ENVIRONMENT / MONITORS ----  (was config/environment.conf, config/monitor.conf)
--------------------------------

hl.env("HYPRCURSOR_SIZE", "24")
hl.env("XCURSOR_SIZE", "24")
hl.env("QT_CURSOR_SIZE", "24")
hl.env("XDG_SCREENSHOTS_DIR", "/home/khoinguyen/screenshots")
hl.env("GDK_SCALE", "1.25")

hl.monitor({ output = "",     mode = "preferred", position = "auto", scale = 1 })
hl.monitor({ output = "DP-1", mode = "preferred", position = "auto", scale = 1.2 })

-------------------
---- AUTOSTART ----  (was config/autostart.conf, config/clipboard.conf)
-------------------

hl.on("hyprland.start", function()
    -- Auto-login is on (headless box), so lock the screen straight away:
    -- the session and its apps start, but the console needs the password.
    hl.exec_cmd("/home/khoinguyen/.local/bin/lock-screen")
    hl.exec_cmd("swaybg -o '*' -i /usr/share/wallpapers/cachyos-wallpapers/Skyscraper.png -m fill")
    hl.exec_cmd("waybar")
    hl.exec_cmd("fcitx5 -d")
    hl.exec_cmd("mako")
    hl.exec_cmd("udiskie --automount --notify --no-tray")
    hl.exec_cmd("nm-applet --indicator")
    hl.exec_cmd("mkfifo /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob && tail -f /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob | wob")
    hl.exec_cmd("/usr/lib/polkit-kde-authentication-agent-1")
    hl.exec_cmd("hyprsunset")
    -- Slow app launch fix
    hl.exec_cmd("systemctl --user import-environment")
    hl.exec_cmd("dbus-update-activation-environment --systemd --all")
    -- Idle / lock
    hl.exec_cmd(idlehandler)
    -- Clipboard persistence
    hl.exec_cmd("wl-clip-persist --clipboard regular")
end)

-----------------------
---- LOOK AND FEEL ----  (was config/variables.conf, decorations.conf, input.conf)
-----------------------

hl.config({
    general = {
        gaps_in     = 3,
        gaps_out    = 5,
        border_size = 3,
        col = {
            active_border   = c.lgreen,
            inactive_border = c.mblue,
        },
        layout = "dwindle",
        snap = {
            enabled = true,
        },
    },

    decoration = {
        active_opacity = 1,
        rounding       = 4,
        blur = {
            size   = 15,
            passes = 2,
            xray   = true,
        },
        shadow = {
            enabled = false,
        },
    },

    group = {
        col = {
            border_active          = c.dgreen,
            border_inactive        = c.lgreen,
            border_locked_active   = c.mgreen,
            border_locked_inactive = c.dblue,
        },
        groupbar = {
            font_family = "Fira Sans",
            text_color  = c.dblue,
            col = {
                active          = c.dgreen,
                inactive        = c.lgreen,
                locked_active   = c.mgreen,
                locked_inactive = c.dblue,
            },
        },
    },

    misc = {
        font_family           = "Fira Sans",
        splash_font_family    = "Fira Sans",
        disable_hyprland_logo = true,
        col = {
            splash = c.lgreen,
        },
        background_color  = c.dblue,
        enable_swallow    = true,
        swallow_regex     = "^(firefox|nautilus|nemo|thunar|btrfs-assistant.)$",
        focus_on_activate = true,
        vrr               = 0,
        -- Allow a restarted locker to take over if the lock app dies, instead
        -- of Hyprland denying it and leaving the lockdead screen up.
        allow_session_lock_restore = true,
    },

    render = {
        direct_scanout = true,
    },

    dwindle = {
        special_scale_factor = 0.8,
        preserve_split       = true,
    },

    master = {
        new_status           = "master",
        special_scale_factor = 0.8,
    },

    input = {
        follow_mouse                = 2,
        float_switch_override_focus = 2,
    },

    binds = {
        allow_workspace_cycles            = true,
        workspace_back_and_forth          = true,
        workspace_center_on               = 1,
        movefocus_cycles_fullscreen       = true,
        window_direction_monitor_fallback = true,
    },

    animations = {
        enabled = true,
    },
})

--------------------
---- ANIMATIONS ----  (was config/animations.conf)
--------------------

hl.curve("overshot", { type = "bezier", points = { {0.13, 0.99}, {0.29, 1.1} } })

hl.animation({ leaf = "windowsIn",     enabled = true, speed = 4, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "windowsOut",    enabled = true, speed = 5, bezier = "default",  style = "popin 80%" })
hl.animation({ leaf = "border",        enabled = true, speed = 5, bezier = "default" })
hl.animation({ leaf = "workspacesIn",  enabled = true, speed = 6, bezier = "overshot", style = "slide" })
hl.animation({ leaf = "workspacesOut", enabled = true, speed = 6, bezier = "overshot", style = "slidefade 80%" })

------------------
---- KEYBINDS ----  (was config/keybinds.conf)
------------------

local function bind(keys, dsp, desc, flags)
    flags = flags or {}
    flags.description = desc
    return hl.bind(keys, dsp, flags)
end
local M = mainMod .. " + "  -- main modifier + key
local S = "SUPER + "        -- Super + Shift/Ctrl variants (same base as M)

-- Apps and basic window actions
bind(M .. "RETURN", hl.dsp.exec_cmd(terminal),    "Opens your preferred terminal emulator (" .. terminal .. ")")
bind(M .. "E",      hl.dsp.exec_cmd(filemanager), "Opens your preferred filemanager (" .. filemanager .. ")")
bind(M .. "Q",      hl.dsp.window.close(),        "Closes (not kill) current window")
bind(S .. "SHIFT + M", hl.dsp.exec_cmd('loginctl terminate-user ""'), "Exits Hyprland by terminating the user sessions")
bind(M .. "V",      hl.dsp.window.float({ action = "toggle" }),      "Switches current window between floating and tiling mode")
bind(M .. "SPACE",  hl.dsp.exec_cmd(applauncher), "Runs your application launcher")
bind(M .. "F",      hl.dsp.window.fullscreen({ action = "toggle" }), "Toggles current window fullscreen mode")
bind(M .. "Y",      hl.dsp.window.pin({ action = "toggle" }),        "Pin current window (shows on all workspaces)")
bind(M .. "J",      hl.dsp.layout("togglesplit"), "Toggles current window split mode")
bind(M .. "B",      hl.dsp.exec_cmd(browser),     "Opens your browser (" .. browser .. ")")
bind(M .. "SHIFT + slash", hl.dsp.exec_cmd("/home/khoinguyen/.local/bin/hypr-keybinds"), "Shows the Hyprland keybind cheatsheet")
bind("Print",        hl.dsp.exec_cmd(shotRegion), "Creates a screenshot of an area")
bind("CTRL + Print", hl.dsp.exec_cmd(shotWindow), "Creates a screenshot of the active window")
bind("ALT + Print",  hl.dsp.exec_cmd(shotScreen), "Creates a screenshot of the active display")

-- Grouping windows
bind(M .. "K",   hl.dsp.group.toggle(), "Toggles current window group mode (ungroup all related)")
bind(M .. "Tab", hl.dsp.group.next(),   "Switches to the next window in the group")

-- Toggle gaps
bind(S .. "SHIFT + G", function() hl.config({ general = { gaps_out = 5, gaps_in = 3 } }) end, "Set CachyOS default gaps")
bind(M .. "G",         function() hl.config({ general = { gaps_out = 0, gaps_in = 0 } }) end, "Remove gaps between window")

-- Volume (wob shows the level)
local wob = " > /tmp/$HYPRLAND_INSTANCE_SIGNATURE.wob"
local held = { repeating = true, locked = true }
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(
    "pactl set-sink-volume @DEFAULT_SINK@ +5% && pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\\d+(?=%)' | awk '{if($1>100) system(\"pactl set-sink-volume @DEFAULT_SINK@ 100%\")}' && pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\\d+(?=%)' | awk '{print $1}' | head -1" .. wob),
    { repeating = true, locked = true, description = "Raise volume" })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(
    "pactl set-sink-volume @DEFAULT_SINK@ -5% && pactl get-sink-volume @DEFAULT_SINK@ | grep -oP '\\d+(?=%)' | awk '{print $1}' | head -1" .. wob),
    { repeating = true, locked = true, description = "Lower volume" })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(
    "amixer sset Master toggle | sed -En '/\\[on\\]/ s/.*\\[([0-9]+)%\\].*/\\1/ p; /\\[off\\]/ s/.*/0/p' | head -1" .. wob),
    { repeating = true, locked = true, description = "Mute audio" })

-- Playback
bind("XF86AudioPlay", hl.dsp.exec_cmd("playerctl play-pause"), "Toggles play/pause")
bind("XF86AudioNext", hl.dsp.exec_cmd("playerctl next"),       "Next track")
bind("XF86AudioPrev", hl.dsp.exec_cmd("playerctl previous"),   "Previous track")

-- Brightness, night mode, lock, waybar
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("brightnessctl s +5%"), { repeating = true, locked = true, description = "Increase brightness 5%" })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("brightnessctl s 5%-"), { repeating = true, locked = true, description = "Decrease brightness 5%" })
bind(M .. "F11", hl.dsp.exec_cmd("~/.local/bin/toggle-night-mode.sh"),           "Toggle warm mode")
bind(M .. "L",   hl.dsp.exec_cmd("/home/khoinguyen/.local/bin/lock-screen"),     "Lock the screen")
bind(M .. "O",   hl.dsp.exec_cmd("killall -SIGUSR2 waybar"),                     "Reload/restarts Waybar")

-- Move window / focus with arrows
local dirs = { left = "left", right = "right", up = "up", down = "down" }
for key, dir in pairs(dirs) do
    bind(S .. "SHIFT + " .. key, hl.dsp.window.move({ direction = dir }), "Move active window " .. dir)
    bind(M .. key,               hl.dsp.focus({ direction = dir }),       "Move focus " .. dir)
end

-- Resize mode (SUPER + R, Escape to leave)
bind(M .. "R", hl.dsp.submap("resize"), "Activates window resizing mode")
local resizeSteps = {
    right = { 15, 0 }, left = { -15, 0 }, up = { 0, -15 }, down = { 0, 15 },
    l     = { 15, 0 }, h    = { -15, 0 }, k  = { 0, -15 }, j    = { 0, 15 },
}
hl.define_submap("resize", function()
    for key, xy in pairs(resizeSteps) do
        bind(key, hl.dsp.window.resize({ x = xy[1], y = xy[2], relative = true }), "Resize (resizing mode)")
    end
    bind("escape", hl.dsp.submap("reset"), "Ends window resizing mode")
end)

-- Quick resize (SUPER + CTRL + SHIFT + arrows / hjkl)
for key, xy in pairs(resizeSteps) do
    bind(S .. "CTRL + SHIFT + " .. key, hl.dsp.window.resize({ x = xy[1], y = xy[2], relative = true }), "Resize window")
end

-- Mouse: SUPER + LMB drag moves, SUPER + RMB drag resizes
hl.bind(M .. "mouse:272", hl.dsp.window.drag(),   { mouse = true, description = "Drag window" })
hl.bind(M .. "mouse:273", hl.dsp.window.resize(), { mouse = true, description = "Resize the window" })

-- Workspaces 1-10
for i = 1, 10 do
    local key = tostring(i % 10)
    bind(M .. key,             hl.dsp.focus({ workspace = i }),                      "Switch to workspace " .. i)
    bind(S .. "CTRL + " .. key,  hl.dsp.window.move({ workspace = i, follow = true }),  "Move window and switch to workspace " .. i)
    bind(S .. "SHIFT + " .. key, hl.dsp.window.move({ workspace = i, follow = false }), "Move window silently to workspace " .. i)
end
bind(S .. "CTRL + left",  hl.dsp.window.move({ workspace = "-1", follow = true }), "Move window and switch to the previous workspace")
bind(S .. "CTRL + right", hl.dsp.window.move({ workspace = "+1", follow = true }), "Move window and switch to the next workspace")

-- Scroll through workspaces
bind(M .. "PERIOD",     hl.dsp.focus({ workspace = "e+1" }),      "Scroll through workspaces incrementally")
bind(M .. "COMMA",      hl.dsp.focus({ workspace = "e-1" }),      "Scroll through workspaces decrementally")
bind(M .. "mouse_down", hl.dsp.focus({ workspace = "e+1" }),      "Scroll through workspaces incrementally")
bind(M .. "mouse_up",   hl.dsp.focus({ workspace = "e-1" }),      "Scroll through workspaces decrementally")
bind(M .. "slash",      hl.dsp.focus({ workspace = "previous" }), "Switch to the previous workspace")

-- Special workspaces (scratchpads)
bind(M .. "minus", hl.dsp.window.move({ workspace = "special" }),              "Move active window to Special workspace")
bind(M .. "equal", hl.dsp.workspace.toggle_special("special"),                 "Toggles the Special workspace")
bind(M .. "F1",    hl.dsp.workspace.toggle_special("scratchpad"),              "Call special workspace scratchpad")
bind(S .. "ALT + SHIFT + F1", hl.dsp.window.move({ workspace = "special:scratchpad", follow = false }), "Move active window to special workspace scratchpad")

----------------------
---- WINDOW RULES ----  (was config/windowrules.conf)
----------------------

-- Float necessary windows
local floatMatches = {
    { class = "^(org.pulseaudio.pavucontrol)" },
    { class = "^$", title = "^(Picture in picture)$" },
    { class = "^$", title = "^(Save File)$" },
    { class = "^$", title = "^(Open File)$" },
    { class = "^(LibreWolf)$", title = "^(Picture-in-Picture)$" },
    { class = "^(blueman-manager)$" },
    { class = "^(xdg-desktop-portal-gtk|xdg-desktop-portal-kde|xdg-desktop-portal-hyprland)(.*)$" },
    { class = "^(polkit-gnome-authentication-agent-1|hyprpolkitagent|org.org.kde.polkit-kde-authentication-agent-1)(.*)$" },
    { class = "^(CachyOSHello)$" },
    { class = "^(zenity)$" },
    { class = "^$", title = "^(Steam - Self Updater)$" },
}
for _, m in ipairs(floatMatches) do
    hl.window_rule({ match = m, float = true })
end

-- Opacity
hl.window_rule({ match = { class = "^(thunar|nemo)$" },                opacity = "0.92" })
hl.window_rule({ match = { class = "^(discord|armcord|webcord)$" },    opacity = "0.96" })
hl.window_rule({ match = { title = "^(QQ|Telegram)$" },                opacity = "0.95" })
hl.window_rule({ match = { title = "^(NetEase Cloud Music Gtk4)$" },   opacity = "0.95" })

-- Picture-in-picture and media/floating terminals: float, 960x540, centered
hl.window_rule({ match = { title = "^(Picture-in-Picture)$" },
    float = true, size = { 960, 540 }, center = true })
hl.window_rule({ match = { title = "^(imv|mpv|danmufloat|termfloat|nemo|ncmpcpp)$" },
    float = true, size = { 960, 540 }, center = true })
hl.window_rule({ match = { title = "^(danmufloat)$" }, pin = true })
hl.window_rule({ match = { title = "^(danmufloat|termfloat)$" }, rounding = 5 })
hl.window_rule({ match = { class = "^(kitty|Alacritty|com[.]mitchellh[.]ghostty)$" }, animation = "slide right" })
hl.window_rule({ match = { class = "^(org.mozilla.firefox)$" }, no_blur = true })

-- Floating windows on workspaces 1-10
hl.window_rule({ match = { float = true, workspace = "w[fv1-10]" },
    border_size = 2, border_color = c.lblue, rounding = 8 })
-- Tiled windows on workspaces 1-10
hl.window_rule({ match = { float = false, workspace = "f[1-10]" },
    border_size = 3, rounding = 4 })

-- Games: Stardew Valley fullscreen, no animation
hl.window_rule({ match = { class = "^(steam_app_413150)$" }, no_anim = true, fullscreen = true })

-------------------------
---- WORKSPACE RULES ----
-------------------------

hl.workspace_rule({ workspace = "w[tv1-10]", gaps_out = 5, gaps_in = 3 })
hl.workspace_rule({ workspace = "f[1]",      gaps_out = 5, gaps_in = 3 })

---------------------
---- LAYER RULES ----
---------------------

hl.layer_rule({ match = { namespace = "logout_dialog" }, animation = "slide top" })
hl.layer_rule({ match = { namespace = "waybar" },        animation = "slide down" })
hl.layer_rule({ match = { namespace = "wallpaper" },     animation = "fade 50%" })
