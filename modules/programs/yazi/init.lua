require("starship"):setup()
require("yafg"):setup({
	editor = "nvim",
	file_arg_format = '"+call cursor({row},{col})" {file}',
})
