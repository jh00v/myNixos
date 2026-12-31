hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.monitor({ output = "desc:AOC Q27G40XMN", mode = "2560x1440@144", position = "auto", scale = 1 })
hl.config({
    input = { kb_layout = "us", accel_profile = "flat", follow_mouse = 1 },
    general = {
        layout = "dwindle", gaps_in = 2, gaps_out = 4, border_size = 2,
        col = { active_border = "rgb(@active@)", inactive_border = "rgb(@inactive@)" },
    },
})

hl.curve("easeOutQuint", { type = "bezier", points = { {0.23, 1}, {0.32, 1} } })
hl.animation({ leaf = "global", enabled = true, speed = 1.5, bezier = "easeOutQuint" })

hl.window_rule({
    name = "picture-in-picture", match = { title = "(?i)^picture[- ]in[- ]picture$" },
    float = true, move = "monitor_w-window_w-24 monitor_h-window_h-24",
})
hl.window_rule({
    name = "utilities", float = true,
    match = { class = "^(org[.]gnome[.]FileRoller|pavucontrol|org[.]pulseaudio[.]pavucontrol)$" },
})

local shell = "@noctalia@"
hl.on("hyprland.start", function()
    hl.exec_cmd(shell)
    hl.exec_cmd("@idle@")
end)

local d = hl.dsp
local function super(key, action)
    hl.bind("SUPER + " .. key, action)
end
local function msg(command)
    return d.exec_cmd(shell .. " msg " .. command)
end

super("Return", d.exec_cmd("@terminal@"))
super("B", d.exec_cmd("@browser@"))
super("Q", d.window.close())
super("Space", msg("panel-toggle launcher"))
super("ALT + L", msg("session lock"))
super("SHIFT + E", msg("panel-toggle session"))
super("N", msg("panel-toggle control-center notifications"))
super("V", msg("panel-toggle clipboard"))
super("F", d.window.fullscreen({ mode = "fullscreen" }))
super("C", d.window.fullscreen({ mode = "maximized" }))

hl.bind("Print", d.exec_cmd("@screenshot@ copysave area"))
hl.bind("CTRL + Print", d.exec_cmd("@screenshot@ copysave output"))
hl.bind("ALT + Print", d.exec_cmd("@screenshot@ copysave active"))
for key, command in pairs({
    AudioPlay = "media toggle", AudioNext = "media next", AudioPrev = "media previous",
    AudioRaiseVolume = "volume-up", AudioLowerVolume = "volume-down", AudioMute = "volume-mute",
    MonBrightnessUp = "brightness-up", MonBrightnessDown = "brightness-down",
}) do
    hl.bind("XF86" .. key, msg(command), { repeating = command:match("up$") ~= nil or command:match("down$") ~= nil })
end

local function navigate(key, direction)
    super(key, d.focus({ direction = direction }))
    super("CTRL + " .. key, d.window.move({ direction = direction }))
end
for letter, direction in pairs({ H = "left", J = "down", K = "up", L = "right" }) do
    for _, key in ipairs({ letter, direction }) do
        navigate(key, direction)
        local monitor = direction:sub(1, 1)
        super("SHIFT + " .. key, d.focus({ monitor = monitor }))
        super("CTRL + SHIFT + " .. key, d.window.move({ monitor = monitor }))
    end
end
navigate("mouse_left", "left")
navigate("mouse_right", "right")
navigate("SHIFT + mouse_up", "left")
navigate("SHIFT + mouse_down", "right")

local function workspace(key, target)
    super(key, d.focus({ workspace = target }))
    super("CTRL + " .. key, d.window.move({ workspace = target }))
end
for i = 1, 5 do workspace(tostring(i), i) end
for _, key in ipairs({ "U", "Page_Down", "mouse_down" }) do workspace(key, "+1") end
for _, key in ipairs({ "I", "Page_Up", "mouse_up" }) do workspace(key, "-1") end
super("Tab", d.focus({ workspace = "previous" }))
