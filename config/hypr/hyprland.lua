-- Hyprland 0.57+ Lua Configuration (Tokyo Night + Battery & Hybrid GPU Optimizations)

------------------
---- MONITORS ----
------------------
local function trim(s)
    return (s:gsub("^%s*(.-)%s*$", "%1"))
end

local function load_monitors_conf()
    local home = os.getenv("HOME") or ""
    local f = io.open(home .. "/.config/hypr/monitors.conf", "r")
    if not f then
        return false
    end
    local count = 0
    for line in f:lines() do
        local body = line:match("^%s*monitor%s*=%s*(.+)$")
        if body then
            local parts = {}
            for p in body:gmatch("([^,]+)") do
                table.insert(parts, trim(p))
            end
            local output = parts[1] or ""
            if parts[2] == "disable" then
                hl.monitor({ output = output, disabled = true })
                count = count + 1
            elseif #parts >= 4 then
                local spec = {
                    output   = output,
                    mode     = parts[2],
                    position = parts[3],
                    scale    = tonumber(parts[4]) or parts[4],
                }
                local i = 5
                while i <= #parts do
                    if parts[i] == "mirror" and parts[i + 1] then
                        spec.mirror = parts[i + 1]
                        i = i + 2
                    elseif parts[i] == "transform" and parts[i + 1] then
                        spec.transform = tonumber(parts[i + 1])
                        i = i + 2
                    elseif parts[i] == "vrr" and parts[i + 1] then
                        spec.vrr = tonumber(parts[i + 1])
                        i = i + 2
                    else
                        i = i + 1
                    end
                end
                hl.monitor(spec)
                count = count + 1
            end
        end
    end
    f:close()
    return count > 0
end


local function load_workspaces_conf()
    local home = os.getenv("HOME") or ""
    local f = io.open(home .. "/.config/hypr/workspaces.conf", "r")
    if not f then
        return
    end
    for line in f:lines() do
        local body = line:match("^%s*workspace%s*=%s*(.+)$")
        if body then
            local parts = {}
            for p in body:gmatch("([^,]+)") do
                table.insert(parts, trim(p))
            end
            local ws = parts[1]
            if ws then
                local spec = { workspace = ws }
                for i = 2, #parts do
                    local k, v = parts[i]:match("^([^:]+):(.+)$")
                    if k == "monitor" then
                        spec.monitor = trim(v)
                    elseif k == "default" and trim(v) == "true" then
                        spec.default = true
                    elseif k == "persistent" and trim(v) == "true" then
                        spec.persistent = true
                    end
                end
                hl.workspace_rule(spec)
            end
        end
    end
    f:close()
end

load_workspaces_conf()

if not load_monitors_conf() then
    hl.monitor({
        output   = "",
        mode     = "preferred",
        position = "auto",
        scale    = "auto",
    })
end

---------------------
---- MY PROGRAMS ----
---------------------
local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "$HOME/.local/bin/launcher"
local cheatsheet  = "kitty --class hypr-cheatsheet -e bash ~/.local/bin/hypr-cheatsheet"

-------------------
---- AUTOSTART ----
-------------------
hl.on("hyprland.start", function ()
    hl.exec_cmd("waybar")
    hl.exec_cmd("mako")
    hl.exec_cmd("systemctl --user start hyprpolkitagent")
    hl.exec_cmd("awww-daemon")
    hl.exec_cmd("$HOME/.local/bin/wallpaper restore")
    hl.exec_cmd("easyeffects --service-mode --hide-window")
    hl.exec_cmd("command -v swayosd-server >/dev/null && swayosd-server")
    hl.exec_cmd("command -v hypridle >/dev/null && hypridle")
    hl.exec_cmd("command -v cliphist >/dev/null && wl-paste --type text --watch cliphist store")
    hl.exec_cmd("command -v cliphist >/dev/null && wl-paste --type image --watch cliphist store")
    hl.exec_cmd("command -v hyprsunset >/dev/null && $HOME/.local/bin/night-light --restore")
    hl.exec_cmd("command -v udiskie >/dev/null && udiskie --tray")
    hl.exec_cmd("command -v kdeconnectd >/dev/null && kdeconnectd")
    hl.exec_cmd("command -v kdeconnect-indicator >/dev/null && kdeconnect-indicator")
end)

-------------------------------
---- ENVIRONMENT VARIABLES ----
-------------------------------
hl.env("PATH", (os.getenv("HOME") or "") .. "/.local/bin:" .. (os.getenv("PATH") or ""))
hl.env("XCURSOR_SIZE", "24")
hl.env("HYPRCURSOR_SIZE", "24")
hl.env("QT_QPA_PLATFORMTHEME", "qt6ct")

-----------------------
---- LOOK AND FEEL ----
-----------------------
hl.config({
    general = {
        gaps_in     = 5,
        gaps_out    = 10,
        border_size = 2,

        col = {
            active_border   = { colors = {"rgba(7aa2f7ee)", "rgba(bb9af7ee)"}, angle = 45 },
            inactive_border = "rgba(414868aa)",
        },

        resize_on_border = false,
        allow_tearing    = false,
        layout           = "dwindle",
    },

    decoration = {
        rounding         = 8,
        rounding_power   = 2,
        active_opacity   = 1.0,
        inactive_opacity = 0.96,

        shadow = {
            enabled      = false,
            range        = 4,
            render_power = 3,
            color        = 0xee1a1a1a,
        },

        glow = {
            enabled        = true,
            range          = 10,
            render_power   = 3,
            color          = "rgba(7aa2f744)",
            color_inactive = "rgba(1a1b2600)",
        },

        blur = {
            enabled           = true,
            size              = 5,
            passes            = 2,
            new_optimizations = true,
            vibrancy          = 0.2,
        },
    },

    animations = {
        enabled = true,
    },

    debug = {
        vfr = false,
    },

    render = {
        cm_auto_hdr       = 0,
        cm_enabled        = false,
        send_content_type = false,
    },

    dwindle = {
        preserve_split = true,
    },

    master = {
        new_status = "master",
    },

    scrolling = {
        fullscreen_on_one_column = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo   = true,
        key_press_enables_dpms  = true,
        mouse_move_enables_dpms = true,
        enable_swallow          = true,
        swallow_regex           = [[^(kitty)$]],
        swallow_exception_regex = [[^(floating-tui|power-tui|yazi-tui|cava-tui|settings-tui|hypr-cheatsheet|ytm-tui)$]],
    },

    layers = {
        allow_new_top_layers_over_existing_fullscreen = true,
    },

    input = {
        kb_layout    = "us",
        kb_variant   = "",
        kb_model     = "",
        kb_options   = "",
        kb_rules     = "",
        follow_mouse = 1,
        sensitivity  = 0,

        touchpad = {
            natural_scroll = true,
            tap_to_click   = true,
        },
    },
})

-- Curves & Animations (tuned for smooth 60Hz deceleration)
hl.curve("easeOutExpo",    { type = "bezier", points = { {0.16, 1},    {0.3, 1}     } })
hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

hl.animation({ leaf = "global",        enabled = true,  speed = 6,    bezier = "easeOutExpo" })
hl.animation({ leaf = "border",        enabled = true,  speed = 5.5,  bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 3.6,  bezier = "easeOutExpo" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 3.2,  bezier = "easeOutExpo",  style = "popin 88%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 2.6,  bezier = "easeOutExpo",  style = "popin 88%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 2.8,  bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 2.4,  bezier = "easeOutQuint" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 3.2,  bezier = "easeOutQuint" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 3.2,  bezier = "easeOutExpo" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 2.8,  bezier = "easeOutExpo",  style = "popin 93%" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 2.2,  bezier = "easeOutExpo",  style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 2.4,  bezier = "easeOutQuint" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 2.0,  bezier = "easeOutQuint" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 3.0,  bezier = "easeOutExpo",  style = "slidefade 20%" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 2.8,  bezier = "easeOutExpo",  style = "slidefade 20%" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 2.8,  bezier = "easeOutExpo",  style = "slidefade 20%" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 5,    bezier = "easeOutExpo" })

hl.gesture({
    fingers   = 3,
    direction = "horizontal",
    action    = "workspace",
})

---------------------
---- KEYBINDINGS ----
---------------------
local mainMod = "SUPER"

hl.bind(mainMod .. " + Q",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + C",     hl.dsp.window.close())
hl.bind(mainMod .. " + M",     hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
hl.bind(mainMod .. " + E",         hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + SHIFT + E", hl.dsp.exec_cmd("kitty --class yazi-tui -e yazi"))
hl.bind(mainMod .. " + V",     hl.dsp.window.float({ action = "toggle" }))
hl.bind(mainMod .. " + F",     hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + R",     hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + space", hl.dsp.exec_cmd(menu))
hl.bind(mainMod .. " + slash", hl.dsp.exec_cmd(cheatsheet))
hl.bind(mainMod .. " + F1",    hl.dsp.exec_cmd(cheatsheet))
hl.bind(mainMod .. " + P",     hl.dsp.window.pseudo())
hl.bind(mainMod .. " + J",     hl.dsp.layout("togglesplit"))
hl.bind(mainMod .. " + SHIFT + M", hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/hypr-monitors"))
hl.bind(mainMod .. " + SHIFT + W", hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/wallpaper"))
hl.bind(mainMod .. " + ALT + W",   hl.dsp.exec_cmd("$HOME/.local/bin/wallpaper next"))
hl.bind(mainMod .. " + SHIFT + N", hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/wifi-menu"))
hl.bind(mainMod .. " + SHIFT + V", hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/vpn-menu"))
hl.bind(mainMod .. " + I",         hl.dsp.exec_cmd("kitty --class settings-tui -e $HOME/.local/bin/settings"))
hl.bind(mainMod .. " + SHIFT + B", hl.dsp.exec_cmd("kitty --class power-tui -e $HOME/.local/bin/battery-mode"))
hl.bind(mainMod .. " + Y",         hl.dsp.exec_cmd("kitty --class ytm-tui -e $HOME/.local/bin/cliamp --provider ytmusic"))
hl.bind(mainMod .. " + L",         hl.dsp.exec_cmd("pidof hyprlock || hyprlock"))
hl.bind(mainMod .. " + X",         hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/power-menu"))
hl.bind(mainMod .. " + ALT + V",   hl.dsp.exec_cmd("kitty --class floating-tui -e $HOME/.local/bin/clip-menu"))
hl.bind(mainMod .. " + ALT + C",   hl.dsp.exec_cmd("kitty --class cava-tui -e cava"))
hl.bind(mainMod .. " + SHIFT + C", hl.dsp.exec_cmd("$HOME/.local/bin/color-pick"))
hl.bind(mainMod .. " + ALT + N",   hl.dsp.exec_cmd("$HOME/.local/bin/night-light toggle"))
hl.bind(mainMod .. " + ALT + D",   hl.dsp.exec_cmd("$HOME/.local/bin/dnd-toggle toggle"))
hl.bind(mainMod .. " + SHIFT + P", hl.dsp.exec_cmd("$HOME/.local/bin/screenshot area"))
hl.bind(mainMod .. " + ALT + P",   hl.dsp.exec_cmd("$HOME/.local/bin/screenshot edit"))
hl.bind("Print",                   hl.dsp.exec_cmd("$HOME/.local/bin/screenshot area"))
hl.bind("SHIFT + Print",           hl.dsp.exec_cmd("$HOME/.local/bin/screenshot full"))

-- Move focus with mainMod + arrow keys
hl.bind(mainMod .. " + left",  hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + right", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + up",    hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + down",  hl.dsp.focus({ direction = "down" }))

-- Switch / move workspaces with mainMod + [0-9]
for i = 1, 10 do
    local key = i % 10
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Scratchpad
hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))
hl.bind(mainMod .. " + ALT + M",   hl.dsp.workspace.toggle_special("music"))

-- Scroll through workspaces
hl.bind(mainMod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }))

-- Move/resize windows with mainMod + LMB/RMB
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume & brightness keys
hl.bind("XF86AudioRaiseVolume",  hl.dsp.exec_cmd("$HOME/.local/bin/osd vol-up"),   { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume",  hl.dsp.exec_cmd("$HOME/.local/bin/osd vol-down"), { locked = true, repeating = true })
hl.bind("XF86AudioMute",         hl.dsp.exec_cmd("$HOME/.local/bin/osd vol-mute"), { locked = true, repeating = true })
hl.bind("XF86AudioMicMute",      hl.dsp.exec_cmd("$HOME/.local/bin/osd mic-mute"), { locked = true, repeating = true })
hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("$HOME/.local/bin/osd bri-up"),   { locked = true, repeating = true })
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("$HOME/.local/bin/osd bri-down"), { locked = true, repeating = true })

-- Media keys
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),       { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"), { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),   { locked = true })

--------------------------------
---- WINDOWS AND WORKSPACES ----
--------------------------------
hl.window_rule({
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})

hl.window_rule({
    name  = "fix-xwayland-drags",
    match = {
        class      = "^$",
        title      = "^$",
        xwayland   = true,
        float      = true,
        fullscreen = false,
        pin        = false,
    },
    no_focus = true,
})

hl.window_rule({
    name  = "move-hyprland-run",
    match = { class = "hyprland-run" },
    move  = "20 monitor_h-120",
    float = true,
})

hl.window_rule({
    name   = "float-cheatsheet",
    match  = { class = "hypr-cheatsheet" },
    float  = true,
    size   = "760 600",
    center = true,
})

hl.window_rule({
    name   = "float-tui",
    match  = { class = "floating-tui" },
    float  = true,
    size   = "760 520",
    center = true,
})

hl.window_rule({
    name   = "float-yazi",
    match  = { class = "yazi-tui" },
    float  = true,
    size   = "960 640",
    center = true,
})

hl.window_rule({
    name   = "float-pavucontrol",
    match  = { class = "org.pulseaudio.pavucontrol" },
    float  = true,
    size   = "760 520",
    center = true,
})

hl.window_rule({
    name   = "float-nwg-displays",
    match  = { class = "nwg-displays" },
    float  = true,
    size   = "920 620",
    center = true,
})

hl.window_rule({
    name         = "float-ytm",
    match        = { class = "ytm-tui" },
    float        = true,
    size         = "980 640",
    center       = true,
    idle_inhibit = "focus",
})

hl.window_rule({
    name         = "idle-inhibit-cliamp",
    match        = { title = [[(.*\| cliamp|^cliamp)$]] },
    idle_inhibit = "focus",
})

hl.window_rule({
    name   = "float-easyeffects",
    match  = { class = [[^(com\.github\.wwmm\.easyeffects|easyeffects)$]] },
    float  = true,
    size   = "980 620",
    center = true,
})

hl.layer_rule({
    name         = "blur-waybar",
    match        = { namespace = "waybar" },
    blur         = true,
    ignore_alpha = 0.4,
})

hl.layer_rule({
    name         = "blur-anyrun",
    match        = { namespace = "^(anyrun|launcher)$" },
    blur         = true,
    ignore_alpha = 0.4,
    no_anim      = true,
})

hl.window_rule({
    name   = "float-cava",
    match  = { class = "cava-tui" },
    float  = true,
    size   = "820 320",
    center = true,
})

hl.window_rule({
    name   = "float-power",
    match  = { class = "power-tui" },
    float  = true,
    size   = "780 620",
    center = true,
})

-- Clamshell mode: disable eDP-1 on lid close only if external monitor is attached
hl.bind("switch:on:Lid Switch",  hl.dsp.exec_cmd("$HOME/.local/bin/lid-handler close"), { locked = true })
hl.bind("switch:off:Lid Switch", hl.dsp.exec_cmd("$HOME/.local/bin/lid-handler open"),  { locked = true })

hl.window_rule({
    name   = "float-settings",
    match  = { class = "settings-tui" },
    float  = true,
    size   = "960 640",
    center = true,
})

hl.on("workspace.created", function (ws)
    if ws and ws.name == "special:music" and ws.is_empty then
        hl.exec_cmd("kitty --class ytm-tui -e $HOME/.local/bin/cliamp --provider ytmusic")
    end
end)
