local menus = require("menus")

local function exec(cmd)
	return hl.dsp.exec_cmd(cmd)
end
local function submap(sm)
	return hl.dsp.submap(sm)
end
local function mvws(ws)
	return hl.dsp.focus({ workspace = ws })
end
local function mvwd(ws)
	return hl.dsp.window.move({ workspace = ws, follow = true })
end
local function focusdr(dr)
	return hl.dsp.focus({ direction = dr })
end
local function movedr(dr)
	return hl.dsp.window.move({ direction = dr })
end

local function bind_reset(key, action)
	hl.bind(key, action)
	hl.bind(key, submap("reset"))
end

hl.bind("SUPER_L", submap("main"))
hl.bind("SUPER_R", submap("main"))
hl.bind("XF86AudioNext", exec("playerctl -p spotify next"))
hl.bind("XF86AudioPrev", exec("playerctl -p spotify previous"))
hl.bind(
	"mouse:275",
	exec(
		'bash -c "playerctl -p spotify loop $(case $(playerctl -p spotify loop) in Track) echo Playlist;; Playlist) echo None;; None) echo Track;; esac)"'
	)
)
hl.bind("mouse:276", exec("playerctl -p spotify shuffle toggle"))
hl.bind("XF86MonBrightnessUp", exec("brightnessctl s 5%+"))
hl.bind("XF86MonBrightnessDown", exec("brightnessctl s 5%-"))
hl.bind("XF86AudioRaiseVolume", exec("wpctl set-volume @DEFAULT_SINK@ 5%+"))
hl.bind("XF86AudioLowerVolume", exec("wpctl set-volume @DEFAULT_SINK@ 5%-"))
hl.bind("XF86AudioMute", exec("wpctl set-mute @DEFAULT_SINK@ toggle"))
hl.bind("XF86AudioPlay", exec("playerctl -p spotify play-pause"), { locked = true })

hl.define_submap("main", function()
	hl.bind("SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
	hl.bind("X", hl.dsp.window.close())
	hl.bind("SHIFT + SPACE", hl.dsp.window.float({}))
	hl.bind("H", hl.dsp.layout("focus l"))
	hl.bind("L", hl.dsp.layout("focus r"))
	hl.bind("K", focusdr("u"))
	hl.bind("J", focusdr("d"))
	hl.bind("mouse_up", focusdr("l"))
	hl.bind("mouse_down", focusdr("r"))
	hl.bind("mouse_left", focusdr("u"))
	hl.bind("mouse_right", focusdr("d"))
	hl.bind("SHIFT + H", movedr("l"))
	hl.bind("SHIFT + L", movedr("r"))
	hl.bind("SHIFT + K", movedr("u"))
	hl.bind("SHIFT + J", movedr("d"))
	hl.bind("SLASH", hl.dsp.layout("colresize +conf"))

	for i = 1, 9 do
		hl.bind(tostring(i), mvws(tostring(i)))
		hl.bind("SHIFT + " .. i, mvwd(tostring(i)))
	end
	hl.bind("0", mvws("10"))
	hl.bind("SHIFT + 0", mvwd("10"))

	bind_reset("T", exec("uwsm app -- foot"))
	bind_reset("U", exec("wl-kbptr -o modes=floating,click -o mode_floating.source=detect -o mode_click.button=right"))
	bind_reset("N", exec("wl-kbptr -o modes=floating -o mode_floating.source=detect"))
	bind_reset("F", exec("wl-kbptr -o modes=floating,click -o mode_floating.source=detect"))
	bind_reset("W", exec("hyprctl switchxkblayout all 0 && fuzzel"))
	bind_reset("P", exec("tessen"))
	bind_reset("Y", exec("sleep 1 && flameshot gui"))
	hl.bind("O", exec("swaync-client -t"))
	bind_reset("SHIFT + V", exec("cliphist-fuzzel-img"))
	bind_reset("SHIFT + P", exec("hyprpicker -a"))
	bind_reset("SHIFT + B", exec("vaultsearch --fuzzel"))
	hl.bind("R", submap("resize"))
	hl.bind("V", exec("hide_all"))
	hl.bind("escape", submap("reset"))

	for key, cmd in pairs(menus) do
		bind_reset(key, exec(cmd))
	end

	hl.bind("SUPER_L", submap("reset"))
	hl.bind("SUPER_R", submap("reset"))
end)

hl.define_submap("resize", function()
	hl.bind("SHIFT + H", focusdr("l"))
	hl.bind("SHIFT + L", focusdr("r"))
	hl.bind("SHIFT + K", focusdr("u"))
	hl.bind("SHIFT + J", focusdr("d"))
	hl.bind("escape", submap("reset"))
	hl.bind("mouse:273", hl.dsp.window.resize())
	hl.bind("L", hl.dsp.layout("colresize +conf"))
	hl.bind("H", hl.dsp.layout("colresize -conf"))
end)
