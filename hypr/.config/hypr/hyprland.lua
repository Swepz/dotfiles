local home = assert(os.getenv("HOME"), "HOME is not set")
local scripts = home .. "/.config/hypr/scripts"

for name, value in pairs({
	GDK_DISABLE = "vulkan",
	QT_QPA_PLATFORMTHEME = "gtk3",
	QT_WAYLAND_DISABLE_WINDOWDECORATION = "1",
	XCURSOR_SIZE = "24",
	HYPRCURSOR_SIZE = "24",
	ELECTRON_OZONE_PLATFORM_HINT = "wayland",
}) do
	hl.env(name, value)
end

hl.config({
	cursor = {
		no_hardware_cursors = true,
	},
	input = {
		kb_layout = "se, us",
		kb_variant = "nodeadkeys,",
		kb_model = "",
		kb_options = "",
		numlock_by_default = true,
		follow_mouse = 1,
		mouse_refocus = false,
		touchpad = {
			natural_scroll = false,
			scroll_factor = 1.0,
			disable_while_typing = false,
		},
		sensitivity = 0,
	},
	general = {
		gaps_in = 0,
		gaps_out = 0,
		border_size = 1,
		layout = "master",
		resize_on_border = true,
	},
	decoration = {
		rounding = 10,
		active_opacity = 1.0,
		inactive_opacity = 1.0,
		fullscreen_opacity = 1.0,
		blur = {
			enabled = true,
			size = 6,
			passes = 3,
			new_optimizations = true,
			ignore_opacity = true,
			vibrancy = 0.55,
			xray = true,
		},
		shadow = {
			enabled = true,
			range = 15,
			render_power = 3,
			color = "rgba(1a1a1aee)",
		},
	},
	master = {
		new_status = "slave",
		mfact = 0.6,
	},
	binds = {
		workspace_back_and_forth = false,
		allow_workspace_cycles = true,
		pass_mouse_when_bound = false,
	},
	misc = {
		disable_hyprland_logo = true,
		disable_splash_rendering = true,
		initial_workspace_tracking = 0,
	},
	animations = {
		enabled = false,
	},
	xwayland = {
		force_zero_scaling = true,
	},
})

hl.gesture({
	fingers = 3,
	direction = "horizontal",
	action = "workspace",
})

local autostart = {
	"hyprctl setcursor Bibata-Modern-Classic 24",
	"sh -c 'echo Xft.dpi: 154 | xrdb -merge'",
	"systemctl --user start gnome-keyring-daemon.service",
	"sh -c 'exec hyprdynamicmonitors run --enable-lid-events >>\"$HOME/.cache/hyprdynamicmonitors.log\" 2>&1'",
	scripts .. "/gtk.sh",
	"zen-browser",
	"rustdesk",
	"vesktop",
	"sh -c 'dbus-update-activation-environment --systemd --all && systemctl --user start hyprland-session.target'",
}

hl.on("hyprland.start", function()
	for _, command in ipairs(autostart) do
		hl.exec_cmd(command)
	end
end)

local function exec(keys, command, options)
	hl.bind(keys, hl.dsp.exec_cmd(command), options)
end

exec("SUPER + RETURN", "ghostty +new-window")
exec("SUPER + W", "zen-browser")
exec("SUPER + E", "nautilus")
exec("SUPER + SHIFT + E", "ghostty +new-window -e yazi")
exec("SUPER + C", "dms ipc call dash toggle calendar")
exec("SUPER + SHIFT + C", "dcal toggle")
exec("SUPER + CTRL + C", "dms ipc call dankCalendarAgenda toggle")
exec("SUPER + A", "dms ipc call launcher toggleQuery ';'")
hl.on("workspace.created", function(ws)
	if ws.name == "special:dropdown" and ws.is_empty then
		hl.exec_cmd("ghostty +new-window --title=dropdown")
	end
end)
hl.bind("SUPER + code:49", hl.dsp.workspace.toggle_special("dropdown"))

local function set_zoom(offset)
	local current, err = hl.get_config("cursor.zoom_factor")
	if current == nil then
		error(err, 0)
	end
	hl.config({ cursor = { zoom_factor = math.max(1, current + offset) } })
end

hl.bind("SUPER + SHIFT + mouse_down", function()
	set_zoom(0.5)
end)
hl.bind("SUPER + SHIFT + mouse_up", function()
	set_zoom(-0.5)
end)
hl.bind("SUPER + SHIFT + Z", function()
	hl.config({ cursor = { zoom_factor = 1 } })
end)

hl.bind("SUPER + Q", hl.dsp.window.close())
exec("SUPER + SHIFT + Q", "hyprctl activewindow | grep pid | tr -d 'pid:' | xargs kill")
hl.bind("SUPER + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind("SUPER + M", hl.dsp.window.fullscreen({ mode = "maximized" }))
hl.bind("SUPER + T", hl.dsp.window.float({ action = "toggle" }))
hl.bind("SUPER + SHIFT + T", function()
	local workspace = assert(hl.get_active_workspace(), "no active workspace")
	for _, window in ipairs(hl.get_workspace_windows(workspace)) do
		hl.dispatch(hl.dsp.window.float({ window = window }))
	end
end)

local move_offsets = {
	left = { -40, 0 },
	right = { 40, 0 },
	up = { 0, -40 },
	down = { 0, 40 },
}

local function move_window(direction)
	return function()
		local window = hl.get_active_window()
		if window and window.floating then
			local offset = move_offsets[direction]
			hl.dispatch(hl.dsp.window.move({ relative = true, x = offset[1], y = offset[2] }))
		else
			hl.dispatch(hl.dsp.window.swap({ direction = direction }))
		end
	end
end

for key, direction in pairs({
	left = "left",
	right = "right",
	up = "up",
	down = "down",
	h = "left",
	l = "right",
	k = "up",
	j = "down",
}) do
	hl.bind("SUPER + " .. key, hl.dsp.focus({ direction = direction }))
	local offset = move_offsets[direction]
	hl.bind(
		"SUPER + ALT + " .. key,
		hl.dsp.window.resize({ relative = true, x = offset[1], y = -offset[2] }),
		{ repeating = true }
	)
end

for _, direction in ipairs({ "left", "right", "up", "down" }) do
	hl.bind("SUPER + SHIFT + " .. direction, move_window(direction), { repeating = true })
end

hl.bind("SUPER + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind("SUPER + mouse:273", hl.dsp.window.resize(), { mouse = true })
hl.bind("SUPER + code:20", hl.dsp.layout("mfact -0.05"), { repeating = true })
hl.bind("SUPER + code:21", hl.dsp.layout("mfact +0.05"), { repeating = true })

hl.bind("SUPER + R", hl.dsp.submap("resize"))
hl.define_submap("resize", function()
	for key, delta in pairs({
		left = { -20, 0 },
		right = { 20, 0 },
		up = { 0, 20 },
		down = { 0, -20 },
		h = { -20, 0 },
		l = { 20, 0 },
		k = { 0, 20 },
		j = { 0, -20 },
	}) do
		hl.bind(key, hl.dsp.window.resize({ relative = true, x = delta[1], y = delta[2] }), { repeating = true })
	end
	hl.bind("escape", hl.dsp.submap("reset"))
	hl.bind("return", hl.dsp.submap("reset"))
end)
hl.bind("SUPER + G", hl.dsp.group.toggle())
hl.bind("ALT + Tab", function()
	hl.dispatch(hl.dsp.window.cycle_next())
	hl.dispatch(hl.dsp.window.bring_to_top())
end, { repeating = true })
exec("SUPER + SPACE", "hyprctl switchxkblayout all next")

exec("SUPER + CTRL + R", "hyprctl reload")
hl.bind("SUPER + SHIFT + A", function()
	local enabled, err = hl.get_config("animations.enabled")
	if enabled == nil then
		error(err, 0)
	end
	hl.config({ animations = { enabled = not enabled } })
end)
exec("SUPER + PRINT", "dms screenshot region")
exec("SUPER + ALT + F", "dms screenshot full")
exec("SUPER + ALT + S", "dms screenshot region --no-confirm")
exec("SUPER + ALT + R", scripts .. "/toggle-record.sh")
exec("SUPER + CTRL + X", "dms ipc call powermenu toggle")
exec("SUPER + SHIFT + W", "dms ipc call wallpaper next")
exec("SUPER + CTRL + W", "dms ipc call dankdash wallpaper")
exec("SUPER + D", "dms ipc call spotlight toggle")
exec("SUPER + CTRL + K", "dms ipc call hypr toggleBinds")
exec("SUPER + SHIFT + B", "systemctl --user restart dms.service")
exec("SUPER + CTRL + B", "dms ipc call bar toggle index 0")
exec("SUPER + V", "dms ipc call clipboard toggle")
exec("SUPER + SHIFT + N", "dms ipc call notepad toggle")
exec("SUPER + ALT + G", scripts .. "/gamemode.sh")
exec("SUPER + CTRL + L", "loginctl lock-session")
exec("SUPER + SHIFT + H", "dms ipc call night toggle")

local function move_workspace_windows(target)
	return function()
		local source = assert(hl.get_active_workspace(), "no active workspace")
		for _, window in ipairs(hl.get_workspace_windows(source)) do
			hl.dispatch(hl.dsp.window.move({ workspace = target, window = window }))
		end
		hl.dispatch(hl.dsp.focus({ workspace = target }))
	end
end

for workspace = 1, 10 do
	local key = tostring(workspace % 10)
	hl.bind("SUPER + " .. key, hl.dsp.focus({ workspace = workspace }))
	hl.bind("SUPER + SHIFT + " .. key, hl.dsp.window.move({ workspace = workspace }))
	hl.bind("SUPER + CTRL + " .. key, move_workspace_windows(workspace))
end

hl.bind("SUPER + Tab", hl.dsp.focus({ workspace = "m+1" }))
hl.bind("SUPER + SHIFT + Tab", hl.dsp.focus({ workspace = "m-1" }))
hl.bind("SUPER + mouse_down", hl.dsp.focus({ workspace = "r+1" }))
hl.bind("SUPER + mouse_up", hl.dsp.focus({ workspace = "r-1" }))
hl.bind("SUPER + CTRL + down", hl.dsp.focus({ workspace = "emptym" }))
hl.bind("SUPER + CTRL + SHIFT + left", hl.dsp.workspace.move({ monitor = "l" }))
hl.bind("SUPER + CTRL + SHIFT + right", hl.dsp.workspace.move({ monitor = "r" }))
hl.bind("SUPER + ALT + SHIFT + left", hl.dsp.window.move({ monitor = "l" }))
hl.bind("SUPER + ALT + SHIFT + right", hl.dsp.window.move({ monitor = "r" }))

exec("XF86MonBrightnessUp", "brightnessctl -q s +10%")
exec("XF86MonBrightnessDown", "brightnessctl -q s 10%-")
exec("XF86AudioRaiseVolume", "wpctl set-volume -l 1 @DEFAULT_AUDIO_SINK@ 2%+", { locked = true, repeating = true })
exec("XF86AudioLowerVolume", "wpctl set-volume @DEFAULT_AUDIO_SINK@ 2%-", { locked = true, repeating = true })
exec("XF86AudioMute", "wpctl set-mute @DEFAULT_AUDIO_SINK@ toggle")
exec("XF86AudioPlay", "playerctl play-pause")
exec("XF86AudioPause", "playerctl pause")
exec("XF86AudioNext", "playerctl next")
exec("XF86AudioPrev", "playerctl previous")
exec("XF86AudioMicMute", "wpctl set-mute @DEFAULT_AUDIO_SOURCE@ toggle")
exec("XF86ScreenSaver", "loginctl lock-session")
exec("code:238", "brightnessctl -d smc::kbd_backlight s +10")
exec("code:237", "brightnessctl -d smc::kbd_backlight s 10-")

local window_rules = {
	{ match = { title = "^(Picture-in-Picture)$" }, float = true, pin = true, move = { "69.5%", "4%" } },
	{ match = { class = ".*" }, idle_inhibit = "fullscreen" },
	{
		name = "old-school-runescape",
		match = { class = "osclient.exe" },
		float = true,
		size = { 1400, 900 },
		min_size = { 765, 502 },
		center = true,
	},
	{
		name = "osvoid",
		match = { class = "^(osvoid-gui\\.exe)$" },
		float = true,
		size = { 1205, 933 },
		min_size = { 803, 381 },
		center = true,
	},
	{ match = { class = "^(zen)$" }, workspace = "1 silent" },
	{ match = { class = "^(rustdesk)$" }, workspace = "9 silent" },
	{ match = { class = "^(vesktop)$" }, workspace = "10 silent" },
	{
		name = "pavucontrol",
		match = { class = ".*org.pulseaudio.pavucontrol.*" },
		float = true,
		size = { 700, 600 },
		center = true,
		pin = true,
	},
	{ name = "blueman", match = { class = "blueman-manager" }, float = true, size = { 800, 600 }, center = true },
	{
		name = "share-picker",
		match = { class = "hyprland-share-picker" },
		float = true,
		pin = true,
		center = true,
		size = { 600, 400 },
	},
	{
		name = "file-picker",
		match = { class = "xdg-desktop-portal-gtk", title = "^(Open.*Files?|Save.*Files?|All Files|Save)" },
		float = true,
		center = true,
	},
	{ name = "file-opener", match = { title = "^(file-opener)$" }, float = true, size = { 1400, 900 }, center = true },
	{ name = "dropdown-terminal", match = { title = "^(dropdown)$" }, workspace = "special:dropdown silent" },
}

for _, rule in ipairs(window_rules) do
	hl.window_rule(rule)
end

exec(
	"SUPER + ALT + D",
	"/usr/lib/hyprwhspr/config/hyprland/hyprwhspr-tray.sh record",
	{ description = "Speech-to-text" }
)

require("monitors")

-- DMS Include Configs
require("dms.layout")
require("dms.colors")
require("dms.binds")
require("dms.binds-user")

hl.config({ general = { resize_on_border = true, extend_border_grab_area = 15 } })
