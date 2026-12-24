hl.monitor({
    output   = "",
    mode     = "preferred",
    position = "auto",
    scale    = "1",
})

local terminal    = "kitty"
local fileManager = "dolphin"
local menu        = "rofi"

hl.on("hyprland.start", function ()
    -- hl.exec_cmd("wl-paste --type text --watch cliphist store")
    -- hl.exec_cmd("wl-paste --type image --watch cliphist store")
    hl.exec_cmd("noctalia")
    hl.exec_cmd("/usr/lib/pam_kwallet_init")
    hl.exec_cmd("fcitx5 &")
    hl.exec_cmd("systemctl --user start plasma-polkit-agent.service")
end)

-- hl.env("LIBVA_DRIVER_NAME","nvidia")
-- hl.env("AQ_DRM_DEVICES","/dev/dri/card2:/dev/dri/card1")
hl.env("XCURSOR_SIZE","24")
hl.env("HYPRCURSOR_SIZE","24")
hl.env("QT_QPA_PLATFORM","wayland")
hl.env("ELECTRON_OZONE_PLATFORM_HINT","auto")
-- hl.env("QT_QPA_PLATFORMTHEME","gtk3")
-- hl.env("QT_QPA_PLATFORMTHEME_QT6","gtk3")
hl.env("XDG_CURRENT_DESKTOP","Hyprland")
hl.env("XDG_SESSION_TYPE","wayland")
hl.env("XDG_SESSION_DESKTOP","Hyprland")

-- ecosystem {
--   enforce_permissions = 1
-- }

-- permission = /usr/(bin|local/bin)/grim, screencopy, allow
-- permission = /usr/(lib|libexec|lib64)/xdg-desktop-portal-hyprland, screencopy, allow
-- permission = /usr/bin/hyprpm, plugin, allow

hl.config({
    general = {
        gaps_in = 3,
        gaps_out = 7,

        border_size = 2,
        no_focus_fallback = true,
        col = {
            active_border = { colors = {"rgba(00ffffff)",  "rgba(66ccffff)"}, angle =  45 },
            inactive_border = "rgba(595959aa)",
        },

        resize_on_border = false,

        allow_tearing = true,

        layout = "master",
    },

    decoration = {
        rounding = 10,
        rounding_power = 2,

        active_opacity = 1.0,
        inactive_opacity = 1.0,

    shadow = {
            enabled = true,
            range = 4,
            render_power = 3,
            color = 0x1a1a1aee,
        },

    blur = {
            enabled = true,
            xray = true,
            size = 4,
            passes = 2,
            new_optimizations = true,
            ignore_opacity = true,
            vibrancy = 0.1696,
        },
    },

    animations = {
        enabled = true,
    },
})

hl.curve("easeOutQuint",   { type = "bezier", points = { {0.23, 1},    {0.32, 1}    } })
hl.curve("easeInOutCubic", { type = "bezier", points = { {0.65, 0.05}, {0.36, 1}    } })
hl.curve("linear",         { type = "bezier", points = { {0, 0},       {1, 1}       } })
hl.curve("almostLinear",   { type = "bezier", points = { {0.5, 0.5},   {0.75, 1}    } })
hl.curve("quick",          { type = "bezier", points = { {0.15, 0},    {0.1, 1}     } })

-- Default springs
hl.curve("easy",           { type = "spring", mass = 1, stiffness = 71.2633, dampening = 15.8273644 })

hl.animation({ leaf = "global",        enabled = true,  speed = 1,   bezier = "default" })
hl.animation({ leaf = "border",        enabled = true,  speed = 1.39, bezier = "easeOutQuint" })
hl.animation({ leaf = "windows",       enabled = true,  speed = 1, spring = "easy" })
hl.animation({ leaf = "windowsIn",     enabled = true,  speed = 1,  spring = "easy",         style = "popin 87%" })
hl.animation({ leaf = "windowsOut",    enabled = true,  speed = 19, bezier = "linear",       style = "popin 87%" })
hl.animation({ leaf = "fadeIn",        enabled = true,  speed = 1.73, bezier = "almostLinear" })
hl.animation({ leaf = "fadeOut",       enabled = true,  speed = 1.46, bezier = "almostLinear" })
hl.animation({ leaf = "fade",          enabled = true,  speed = 1.03, bezier = "quick" })
hl.animation({ leaf = "layers",        enabled = true,  speed = 1.81, bezier = "easeOutQuint" })
hl.animation({ leaf = "layersIn",      enabled = true,  speed = 1,    bezier = "easeOutQuint", style = "fade" })
hl.animation({ leaf = "layersOut",     enabled = true,  speed = 1.5,  bezier = "linear",       style = "fade" })
hl.animation({ leaf = "fadeLayersIn",  enabled = true,  speed = 1.79, bezier = "almostLinear" })
hl.animation({ leaf = "fadeLayersOut", enabled = true,  speed = 1.39, bezier = "almostLinear" })
hl.animation({ leaf = "workspaces",    enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesIn",  enabled = true,  speed = 1.21, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "workspacesOut", enabled = true,  speed = 1.94, bezier = "almostLinear", style = "fade" })
hl.animation({ leaf = "zoomFactor",    enabled = true,  speed = 7,    bezier = "quick" })

-- Ref https://wiki.hypr.land/Configuring/Basics/Workspace-Rules/
-- "Smart gaps" / "No gaps when only"
-- uncomment all if you wish to use that.
-- hl.workspace_rule({ workspace = "w[tv1]", gaps_out = 0, gaps_in = 0 })
-- hl.workspace_rule({ workspace = "f[1]",   gaps_out = 0, gaps_in = 0 })
-- hl.window_rule({
--     name  = "no-gaps-wtv1",
--     match = { float = false, workspace = "w[tv1]" },
--     border_size = 0,
--     rounding    = 0,
-- })
-- hl.window_rule({
--     name  = "no-gaps-f1",
--     match = { float = false, workspace = "f[1]" },
--     border_size = 0,
--     rounding    = 0,
-- })

hl.config({
    dwindle = {
        preserve_split = true,
        smart_split = true,
    },

    master = {
        new_status = "master",
        orientation = "horizontal",
        new_on_top = true,
        mfact=0.5,
    },
    scrolling = {
        fullscreen_on_one_column = true,
    },

    misc = {
        force_default_wallpaper = 0,
        disable_hyprland_logo = true,
        disable_splash_rendering = true,
        disable_autoreload = true,
        enable_swallow = false,
        -- layers_hog_keyboard_focus = true,
        always_follow_on_dnd = true,
        vrr = 2,
    },

    cursor = {
        no_warps = true
    },

    input = {
        kb_layout = "us",
        kb_variant = "",
        kb_options = "",
        kb_model = "",
        kb_rules = "",

        follow_mouse = 2,

        sensitivity = -1, -- -1.0 - 1.0, 0 means no modification.
        accel_profile = "adaptive",

        repeat_delay = 350,
        repeat_rate = 50,

        touchpad = {
            natural_scroll = true,
        },
    },
})

hl.gesture({
    fingers = 3,
    direction = "horizontal",
    action = "workspace",
})

hl.device({
    name = "logitech-g403-hero-gaming-mouse",
    sensitivity = -1.0,
    accel_profile = "adaptive",
})

local mainMod = "SUPER"
local ipc = "noctalia msg "

-- Core binds
hl.bind(mainMod .. "+Space", hl.dsp.exec_cmd(ipc .. "panel-toggle launcher"))
hl.bind(mainMod .. "+S", hl.dsp.exec_cmd(ipc .. "panel-toggle control-center"))
hl.bind(mainMod .. "+comma", hl.dsp.exec_cmd(ipc .. "settings-toggle"))
hl.bind("ALT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold"))
hl.bind("ALT + SHIFT + Tab", hl.dsp.exec_cmd(ipc .. "window-switcher hold reverse"))

-- Media keys
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(ipc .. "volume-up"))
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(ipc .. "volume-down"))
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(ipc .. "volume-mute"))
hl.bind("XF86MonBrightnessUp", hl.dsp.exec_cmd(ipc .. "brightness-up"))
hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd(ipc .. "brightness-down"))

-- -- dank material shell
-- hl.bind(mainMod .. " + SPACE",  hl.dsp.exec_cmd("dms ipc call spotlight toggle"))
-- hl.bind(mainMod .. " + V",      hl.dsp.exec_cmd("dms ipc call clipboard toggle"))
-- hl.bind(mainMod .. " + comma",  hl.dsp.exec_cmd("dms ipc call settings toggle"))
-- hl.bind(mainMod .. " + O",      hl.dsp.exec_cmd("dms ipc call hypr toggleOverview"))
--
-- hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("dms ipc call lock lock"))
--
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("dms ipc call audio increment 5"), { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("dms ipc call audio decrement 5"), { locked = true, repeating = true })
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("dms ipc call audio mute"),         { locked = true })
--
-- hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("dms ipc call brightness increment 5"), { locked = true, repeating = true })
-- hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("dms ipc call brightness decrement 5"), { locked = true, repeating = true })

-- Core Window Management
hl.bind(mainMod .. " + RETURN",     hl.dsp.exec_cmd(terminal))
hl.bind(mainMod .. " + Q",          hl.dsp.window.close())
hl.bind(mainMod .. " + E",          hl.dsp.exec_cmd(fileManager))
hl.bind(mainMod .. " + B",          hl.dsp.exec_cmd("firefox"))
hl.bind(mainMod .. " + M",          hl.dsp.window.float({ action = "toggle" }))
-- hl.bind(mainMod .. " + SPACE",   hl.dsp.exec_cmd("rofi -show drun"))
-- hl.bind(mainMod .. " + SPACE",   hl.dsp.exec_cmd(menu .. " --prompt 'Search'"))
hl.bind(mainMod .. " + F",          hl.dsp.window.fullscreen())
hl.bind(mainMod .. " + SHIFT + F4", hl.dsp.exit())
-- hl.bind(mainMod .. " + V",       hl.dsp.exec_cmd("cliphist list | " .. menu .. " -dmenu -display-columns 2 | cliphist decode | wl-copy"))
-- hl.bind(mainMod .. " + S",       hl.dsp.exec_cmd("grimblast --freeze save area - | swappy -f - -o ~/Pictures/Screenshot/$(date +%F-%H-%M-%S).png"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.exec_cmd("grimblast --freeze save area /tmp/scr.png && swappy -f /tmp/scr.png -o ~/Pictures/Screenshot/$(date +%F-%H-%M-%S).png"))
-- hl.bind("Print",                 hl.dsp.exec_cmd("grimblast --freeze save screen /tmp/scr.png && swappy -f /tmp/scr.png -o ~/Pictures/Screenshot/$(date +%F-%H-%M-%S).png"))
-- hl.bind(mainMod .. " + S",          hl.dsp.exec_cmd("grim -g $(slurp) - | satty -f -"))
-- hl.bind(mainMod .. " + SHIFT + S",  hl.dsp.exec_cmd("grim -g '$(slurp)' - | satty -f -"))
-- hl.bind("Print",                    hl.dsp.exec_cmd("grim -g '$(slurp)' - | satty -f -"))
-- hl.bind(mainMod .. " + ALT + L", hl.dsp.exec_cmd("hyprlock"))

-- hl.bind("XF86MonBrightnessUp",   hl.dsp.exec_cmd("~/.local/bin/brightnesscontrol i 5"))
-- hl.bind("XF86MonBrightnessDown", hl.dsp.exec_cmd("~/.local/bin/brightnesscontrol d 5"))
--
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("~/.local/bin/volumecontrol m"))
-- hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"))
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("~/.local/bin/volumecontrol i 5"))
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("~/.local/bin/volumecontrol d 5"))

hl.bind(mainMod .. " + H", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + L", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + J", hl.dsp.focus({ direction = "down" }))
hl.bind(mainMod .. " + K", hl.dsp.focus({ direction = "up" }))

hl.bind(mainMod .. " + SHIFT + H", hl.dsp.window.swap({ direction = "left" }))
hl.bind(mainMod .. " + SHIFT + L", hl.dsp.window.swap({ direction = "right" }))
hl.bind(mainMod .. " + SHIFT + K", hl.dsp.window.swap({ direction = "up" }))
hl.bind(mainMod .. " + SHIFT + J", hl.dsp.window.swap({ direction = "down" }))

-- Switch / Move to Workspaces
for i = 1, 10 do
    local key = i % 10  -- 10 maps to key 0
    hl.bind(mainMod .. " + " .. key,         hl.dsp.focus({ workspace = i }))
    hl.bind(mainMod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = i }))
end

-- Workspace Navigation
hl.bind(mainMod .. " + TAB",                  hl.dsp.focus({ workspace = "previous" }))

-- Scroll through workspaces with mouse
hl.bind(mainMod .. " + mouse_up",             hl.dsp.focus({ workspace = "r-1" }), { mouse = true })
hl.bind(mainMod .. " + mouse_down",           hl.dsp.focus({ workspace = "r+1" }), { mouse = true })
hl.bind(mainMod .. " + bracketright",         hl.dsp.focus({ workspace = "r+1" }))
hl.bind(mainMod .. " + bracketleft",          hl.dsp.focus({ workspace = "r-1" }))
hl.bind(mainMod .. " + SHIFT + bracketright", hl.dsp.focus({ workspace = "e+1" }))
hl.bind(mainMod .. " + SHIFT + bracketleft",  hl.dsp.focus({ workspace = "e-1" }))

-- Special workspace (scratchpad)
-- hl.bind(mainMod .. " + S",         hl.dsp.workspace.toggle_special("magic"))
-- hl.bind(mainMod .. " + SHIFT + S", hl.dsp.window.move({ workspace = "special:magic" }))

-- Move/Resize Windows with Mouse
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(),   { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Laptop multimedia keys for volume and LCD brightness
-- hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd("wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 5%+"), { locked = true, repeating = true })
-- hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd("wpctl set-volume @DEFAULT_AUDIO_SINK@ 5%-"),      { locked = true, repeating = true })
-- hl.bind("XF86AudioMute",        hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle"),     { locked = true, repeating = true })
-- hl.bind("XF86AudioMicMute",     hl.dsp.exec_cmd("wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle"),   { locked = true, repeating = true })
-- hl.bind("XF86MonBrightnessUp",  hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%+"),                  { locked = true, repeating = true })
-- hl.bind("XF86MonBrightnessDown",hl.dsp.exec_cmd("brightnessctl -e4 -n2 set 5%-"),                  { locked = true, repeating = true })

-- Media Keys (requires playerctl)
hl.bind("XF86AudioNext",  hl.dsp.exec_cmd("playerctl next"),        { locked = true })
hl.bind("XF86AudioPause", hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPlay",  hl.dsp.exec_cmd("playerctl play-pause"),  { locked = true })
hl.bind("XF86AudioPrev",  hl.dsp.exec_cmd("playerctl previous"),    { locked = true })

local suppressMaximizeRule = hl.window_rule({
    -- Ignore maximize requests from all apps. You'll probably like this.
    name  = "suppress-maximize-events",
    match = { class = ".*" },
    suppress_event = "maximize",
})
-- suppressMaximizeRule:set_enabled(false)

hl.window_rule({
    match = { class = "dev.noctalia.Noctalia" },
    float = true,
    size = { 1080, 920 },
})

hl.layer_rule({
  name = "noctalia-no-anim",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  no_anim = true,
})

hl.layer_rule({
  name = "noctalia-blur",
  match = {
    namespace = "^noctalia-(bar-.+|notification|dock|panel|attached-panel|osd|window-switcher)$",
  },
  ignore_alpha = 0.5,
  blur = true,
  blur_popups = true,
})

hl.window_rule({
    -- Fix some dragging issues with XWayland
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
    name = "floating settings",
    match ={ class = "^(com.saivert.pwvucontrol)$", },
    float = true,
    center = true,
    size = {"(monitor_w*1000/1920)", "(monitor_h*800/1080)" },
})

hl.window_rule({
  match = { class = "cs2" }, immediate = true
})

hl.window_rule({
    match = {
        title = "^(Settings)$",
        class = "^(org.quickshell)$",
    },
    float = true,
})
