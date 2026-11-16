hl.config({
	general = {
		layout = "dwindle",
	},

	dwindle = {
		preserve_split = true,
		pseudotile = true,
	},

	master = {
		new_status = "slave",
		mfact = 0.55,
		orientation = "left",
	},

	scrolling = {
		fullscreen_on_one_column = true,
		column_width = 0.5,
	},
})
