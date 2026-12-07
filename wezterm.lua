-- Pull in the wezterm API
local wezterm = require("wezterm")

local config = wezterm.config_builder()

config.max_fps = 144

config.font_size = 12.0
-- matches gruvbox.nvim (dark, medium contrast)
config.color_scheme = "GruvboxDark"
config.window_padding = {
	left = 0,
	right = 0,
	top = 0,
	bottom = 0,
}

-- Background image, dimmed and tinted with gruvbox bg so text stays readable.
-- Only visible in Neovim when its transparency is on (<leader>ut).
config.background = {
	{
		source = { File = wezterm.config_dir .. "/pic.jpg" },
		hsb = { brightness = 0.3 }, -- dim the image
		-- fill the window (crops the edges) instead of tiling
		width = "Cover",
		height = "Contain",
		horizontal_align = "Center",
		vertical_align = "Middle",
		repeat_x = "NoRepeat",
		repeat_y = "NoRepeat",
	},
	{
		-- gruvbox bg0 tint on top; lower opacity = more image
		source = { Color = "#282828" },
		width = "100%",
		height = "100%",
		opacity = 0.75,
	},
}

config.scrollback_lines = 10000

-- Neovim: undercurl + coloured underlines (needs ~/.terminfo/w/wezterm installed)
config.term = "wezterm"
-- Lets Neovim tell apart <C-i>/<Tab>, <C-m>/<CR> etc. (only active when an app asks for it)
config.enable_kitty_keyboard = true

-- tabs
config.use_fancy_tab_bar = false
config.hide_tab_bar_if_only_one_tab = true

config.leader = {
	key = "Space",
	mods = "CTRL",
	timeout_milliseconds = 1000,
}

config.warn_about_missing_glyphs = false

-- smart-splits.nvim integration: Ctrl+hjkl moves and Ctrl+Alt+hjkl resizes across
-- Neovim windows and WezTerm panes. When the active pane is Neovim the key is
-- passed through and smart-splits.nvim decides whether to hand back to WezTerm.
local function is_vim(pane)
	return pane:get_user_vars().IS_NVIM == "true"
end

local direction_keys = { h = "Left", j = "Down", k = "Up", l = "Right" }

local function split_nav(resize_or_move, key)
	local mods = resize_or_move == "resize" and "CTRL|META" or "CTRL"
	return {
		key = key,
		mods = mods,
		action = wezterm.action_callback(function(win, pane)
			if is_vim(pane) then
				win:perform_action({ SendKey = { key = key, mods = mods } }, pane)
			elseif resize_or_move == "resize" then
				win:perform_action({ AdjustPaneSize = { direction_keys[key], 3 } }, pane)
			else
				win:perform_action({ ActivatePaneDirection = direction_keys[key] }, pane)
			end
		end),
	}
end

-- keymaps
config.keys = {
	split_nav("move", "h"),
	split_nav("move", "j"),
	split_nav("move", "k"),
	split_nav("move", "l"),
	split_nav("resize", "h"),
	split_nav("resize", "j"),
	split_nav("resize", "k"),
	split_nav("resize", "l"),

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
	{ key = "g", mods = "LEADER", action = wezterm.action.PaneSelect },
	{ key = "w", mods = "CTRL | SHIFT", action = wezterm.action.CloseCurrentTab({ confirm = false }) },

	{
		key = "E",
		mods = "CTRL|SHIFT",
		action = wezterm.action.PromptInputLine({
			description = "Enter new name for tab",
			action = wezterm.action_callback(function(window, pane, line)
				if line then
					window:active_tab():set_title(line)
				end
			end),
		}),
	},

	{
		key = "LeftArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.MoveTabRelative(-1),
	},
	{
		key = "RightArrow",
		mods = "CTRL|SHIFT",
		action = wezterm.action.MoveTabRelative(1),
	},
}

-- Workspaces: one per project, each with its own tabs and panes
table.insert(config.keys, {
	-- fuzzy-pick an existing workspace
	key = "s",
	mods = "LEADER",
	action = wezterm.action.ShowLauncherArgs({ flags = "FUZZY|WORKSPACES" }),
})
table.insert(config.keys, {
	-- create (or jump to) a workspace by name
	key = "n",
	mods = "LEADER",
	action = wezterm.action.PromptInputLine({
		description = "Workspace name",
		action = wezterm.action_callback(function(window, pane, line)
			if line and line ~= "" then
				window:perform_action(wezterm.action.SwitchToWorkspace({ name = line }), pane)
			end
		end),
	}),
})
table.insert(config.keys, { key = "[", mods = "LEADER", action = wezterm.action.SwitchWorkspaceRelative(-1) })
table.insert(config.keys, { key = "]", mods = "LEADER", action = wezterm.action.SwitchWorkspaceRelative(1) })

-- Show the current workspace name on the right of the tab bar
wezterm.on("update-right-status", function(window, _)
	window:set_right_status(" " .. window:active_workspace() .. " ")
end)

-- Leader + 1..9 jumps straight to that tab
for i = 1, 9 do
	table.insert(config.keys, {
		key = tostring(i),
		mods = "LEADER",
		action = wezterm.action.ActivateTab(i - 1),
	})
end

local is_linux = function()
	return wezterm.target_triple:find("linux") ~= nil
end

-- config.window_decorations = "NONE | RESIZE"
if not is_linux() then
	config.default_prog = { "powershell.exe", "-NoLogo", "-ExecutionPolicy", "RemoteSigned" }
end

-- and finally, return the configuration to wezterm
return config
