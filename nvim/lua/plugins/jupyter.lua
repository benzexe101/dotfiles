return {
  {
    "GCBallesteros/jupytext.nvim",
    lazy = false,
    main = "jupytext",
    opts = { style = "percent" },
  },
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false,
    build = ":UpdateRemotePlugins",
    init = function()
      local bin = vim.fn.expand("~/.local/share/nvim-lazyvim/jupyter-venv/bin")
      vim.g.python3_host_prog = bin .. "/python"
      vim.env.PATH = bin .. ":" .. vim.env.PATH
      vim.g.molten_virt_text_output = true
    end,
    keys = {
      { "<leader>jr", ":<C-u>MoltenEvaluateVisual<CR>", mode = "x", desc = "Run selected Python code" },
    },
  },
}
