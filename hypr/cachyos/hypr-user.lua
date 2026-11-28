local hostname = io.popen("hostname"):read("*l")
local home = os.getenv("HOME")

-- Load private hardware identifiers.
local monitor_ids = {}
local private_file = home .. "/.config/dotfiles-local/monitors.lua"

local ok, settings = pcall(dofile, private_file)

if ok and type(settings) == "table" then
	monitor_ids = settings
end

if hostname == "BenX1" then
	-- Laptop display.
	hl.monitor({
		output = "eDP-1",
		disabled = false,
		mode = "2880x1800@120",
		position = "4640x0",
		scale = 2,
	})

	-- Left external monitor.
	if monitor_ids.left then
		hl.monitor({
			output = monitor_ids.left,
			mode = "2560x1440@180",
			position = "1440x0",
			scale = 1.6,
			vrr = 0,
		})
	end

	-- Right external monitor.
	if monitor_ids.right then
		hl.monitor({
			output = monitor_ids.right,
			mode = "2560x1440@180",
			position = "3040x0",
			scale = 1.6,
			vrr = 0,
		})
	end
else
	-- Desktop tower layout.
	hl.monitor({
		output = "DP-3",
		mode = "2560x1440@143.99",
		position = "0x0",
		scale = 1,
	})

	hl.monitor({
		output = "DP-1",
		mode = "2560x1440@143.99",
		position = "2560x0",
		scale = 1,
	})

	hl.monitor({
		output = "DVI-I-1",
		disabled = true,
	})
end

-- Toggle the keyboard shortcut cheatsheet.
hl.bind("SUPER + slash", hl.dsp.exec_cmd("bash " .. home .. "/.config/hypr/scripts/cheatsheet-toggle.sh"))

-- Focus windows with Vim-style directions.
hl.bind("SUPER + H", hl.dsp.focus({ direction = "left" }))
hl.bind("SUPER + J", hl.dsp.focus({ direction = "down" }))
hl.bind("SUPER + K", hl.dsp.focus({ direction = "up" }))
hl.bind("SUPER + L", hl.dsp.focus({ direction = "right" }))

-- Move windows with Vim-style directions.
hl.bind("SUPER + SHIFT + H", hl.dsp.window.move({ direction = "left" }))
hl.bind("SUPER + SHIFT + J", hl.dsp.window.move({ direction = "down" }))
hl.bind("SUPER + SHIFT + K", hl.dsp.window.move({ direction = "up" }))
hl.bind("SUPER + SHIFT + L", hl.dsp.window.move({ direction = "right" }))

-- Handle laptop lid events.
if hostname == "BenX1" then
	hl.bind(
		"switch:Lid Switch",
		hl.dsp.exec_cmd("bash " .. home .. "/.config/hypr/scripts/clamshell.sh"),
		{ locked = true }
	)
end
-- Open the ebook library.
hl.bind("SUPER + SHIFT + P", hl.dsp.exec_cmd(home .. "/.local/bin/pdf-picker"))
