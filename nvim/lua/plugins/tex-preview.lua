return {
	"frabjous/knap",
	ft = "tex",
	init = function()
		vim.g.knap_settings = {
			texoutputext = "html",
			textohtml = [[pandoc -f latex -s --mathml --metadata pagetitle=LaTeX --variable 'header-includes=<meta http-equiv="refresh" content="1">' -o %outputfile%]],
			textohtmlbufferasstdin = true,
			textohtmlviewerlaunch = "xdg-open %outputfile%",
			textohtmlviewerrefresh = "none",
		}
	end,
	keys = {
		{
			"<F7>",
			function()
				require("knap").toggle_autopreviewing()
			end,
			ft = "tex",
			desc = "Toggle LaTeX browser preview",
		},
	},
}
