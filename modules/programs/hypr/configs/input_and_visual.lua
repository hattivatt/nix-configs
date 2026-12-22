hl.config({
	["animations"] = {
		["animation"] = {
			"windows, 1, 7, myBezier",
			"windowsOut, 1, 7, default, popin 80%",
			"border, 1, 10, default",
			"borderangle, 1, 8, default",
			"fade, 1, 7, default",
			"workspaces, 1, 6, default",
			"specialWorkspace, 1, 6, default, fade",
		},
		["bezier"] = {
			"myBezier, 0.05, 0.9, 0.1, 1.05",
		},
		["enabled"] = true,
	},
	["cursor"] = {
		["hide_on_key_press"] = true,
		["inactive_timeout"] = 10,
		["no_warps"] = true,
	},
	["general"] = {
		["allow_tearing"] = false,
		["gaps_in"] = 2,
		["gaps_out"] = 5,
		["layout"] = "scrolling",
	},
	["input"] = {
		["follow_mouse"] = 2,
		["kb_layout"] = "uni_orto,uni_orto",
		["kb_options"] = "grp:caps_toggle,grp_led:caps",
		["kb_variant"] = "unieng,unirus",
		["sensitivity"] = 0,
		["repeat_rate"] = 40,
		["repeat_delay"] = 250,
		["touchpad"] = {
			["natural_scroll"] = false,
			["tap_to_click"] = true,
		},
	},
	["scrolling"] = {
		["column_width"] = 0.5,
		["explicit_column_widths"] = "0.5, 0.98",
		["focus_fit_method"] = 1,
		["fullscreen_on_one_column"] = true,
		["wrap_focus"] = true,
	},
	["binds"] = {
		["hide_special_on_workspace_change"] = true,
		["workspace_back_and_forth"] = true,
	},
	["misc"] = {
		["disable_hyprland_logo"] = true,
		["disable_splash_rendering"] = true,
		["allow_session_lock_restore"] = true,
		["mouse_move_enables_dpms"] = true,
		["key_press_enables_dpms"] = true,
	},
	["ecosystem"] = {
		["no_update_news"] = true,
		["no_donation_nag"] = true,
	},
})

hl.monitor({
	["mode"] = "preferred",
	["output"] = "",
	["position"] = "auto",
	["scale"] = 1,
})
