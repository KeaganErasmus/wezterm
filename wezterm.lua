-- Pull in the wezterm API
local wezterm = require("wezterm")

local mux = wezterm.mux
local config = wezterm.config_builder()

config.font_size = 16.0
config.window_padding = {
	left = 0,
	right = 0,
	top = 0,
	bottom = 0,
}

-- tabs
config.use_fancy_tab_bar = false

config.leader = {
	key = "a",
	mods = "CTRL",
	timeout_milliseconds = 1000,
}

-- keymaps
config.keys = {

	{
		key = "X",
		mods = "CTRL|SHIFT",
		action = wezterm.action.ActivateCopyMode,
	},
	{
		key = "H",
		mods = "CTRL|SHIFT|ALT",
		action = wezterm.action.SplitPane({
			direction = "Right",
			size = { Percent = 50 },
		}),
	},
	{
		key = "V",
		mods = "CTRL|SHIFT|ALT",
		action = wezterm.action.SplitPane({
			direction = "Down",
			size = { Percent = 50 },
		}),
	},
	{
		key = "K",
		mods = "CTRL|SHIFT",
		action = wezterm.action.AdjustPaneSize({ "Left", 5 }),
	},

	{
		key = "L",
		mods = "CTRL|SHIFT",
		action = wezterm.action.AdjustPaneSize({ "Right", 5 }),
	},
	{
		key = "N",
		mods = "CTRL|SHIFT",
		action = wezterm.action.AdjustPaneSize({ "Up", 5 }),
	},
	{
		key = "U",
		mods = "CTRL|SHIFT",
		action = wezterm.action.AdjustPaneSize({ "Down", 5 }),
	},

	{ key = "g", mods = "CTRL", action = wezterm.action.PaneSelect },
	{ key = "w", mods = "CTRL | SHIFT", action = wezterm.action.CloseCurrentTab({ confirm = false }) },
}

local is_linux = function()
	return wezterm.target_triple:find("linux") ~= nil
end

config.window_decorations = "NONE | RESIZE"
if not is_linux() then
	config.default_prog = { "powershell.exe", "-NoLogo", "-ExecutionPolicy", "RemoteSigned" }
end

-- and finally, return the configuration to wezterm
return config
