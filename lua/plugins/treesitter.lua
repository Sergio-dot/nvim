return {
	"nvim-treesitter/nvim-treesitter",
	branch = "main",
	lazy = false,
	build = ":TSUpdate",
	config = function()
		local ts = require("nvim-treesitter")

		ts.setup({
			-- Configuration options for the new 'main' branch
			-- Parsers are installed in the standard data directory by default
		})

		-- Ensure these parsers are present (no-op if already installed)
		ts.install({ "hcl", "terraform", "python" })

		-- .tfvars files use the terraform grammar
		vim.treesitter.language.register("terraform", "terraform-vars")

		-- Enable highlighting via Neovim's built-in Treesitter API
		-- This is required on the 'main' branch rewrite
		vim.api.nvim_create_autocmd("FileType", {
			pattern = {
				"go",
				"gowork",
				"gomod",
				"json",
				"jsonc",
				"yaml",
				"lua",
				"python",
				"terraform",
				"terraform-vars",
				"hcl",
			},
			callback = function()
				vim.treesitter.start()
			end,
		})

		-- Enable Treesitter-based folding
		vim.api.nvim_create_autocmd("FileType", {
			pattern = { "go", "json", "jsonc", "yaml", "lua", "python", "terraform", "terraform-vars", "hcl" },
			callback = function()
				vim.wo.foldmethod = "expr"
				vim.wo.foldexpr = "v:lua.vim.treesitter.foldexpr()"
			end,
		})
	end,
}
