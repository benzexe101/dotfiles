return {
	"brianhuster/live-preview.nvim",
	cmd = { "LivePreview" },
	keys = {
		{ "<leader>lp", "<cmd>LivePreview start<cr>", desc = "Open browser preview" },
		{ "<leader>lc", "<cmd>LivePreview close<cr>", desc = "Close browser preview" },
	},
	config = function()
		vim.api.nvim_create_autocmd({ "TextChanged", "TextChangedI" }, {
			group = vim.api.nvim_create_augroup("HtmlPreviewAutosave", { clear = true }),
			pattern = { "*.html", "*.htm" },
			callback = function(event)
				local buf = event.buf
				local tick = vim.api.nvim_buf_get_changedtick(buf)

				vim.defer_fn(function()
					if not vim.api.nvim_buf_is_loaded(buf) then
						return
					end

					if vim.api.nvim_buf_get_changedtick(buf) ~= tick then
						return
					end

					if vim.bo[buf].modified and vim.bo[buf].modifiable then
						vim.api.nvim_buf_call(buf, function()
							vim.cmd("silent update")
						end)
					end
				end, 500)
			end,
		})
	end,
}
