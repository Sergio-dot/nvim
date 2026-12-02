return {
	"stevearc/conform.nvim",
	event = { "BufWritePre" },
	cmd = { "ConformInfo" },
	keys = {
		{
			"<leader>cf",
			function()
				require("conform").format({ async = true, lsp_fallback = true })
			end,
			mode = "n",
			desc = "Format buffer",
		},
		{
			"<leader>cf",
			function()
				require("conform").format({ async = true, lsp_fallback = true })
			end,
			mode = "v",
			desc = "Format selection",
		},
	},
	opts = {
		formatters_by_ft = {
			go = { "goimports", "gofumpt" },
			gomod = { "gofumpt" },
			javascript = { "prettier" },
			typescript = { "prettier" },
			javascriptreact = { "prettier" },
			typescriptreact = { "prettier" },
			css = { "prettier" },
			html = { "prettier" },
			json = { "prettier" },
			yaml = { "prettier" },
			sh = { "shfmt" },
			bash = { "shfmt" },
			terraform = { "terraform_fmt" },
			["terraform-vars"] = { "terraform_fmt" },
			hcl = { "terraform_fmt" },
		},
		format_on_save = function(bufnr)
			if vim.bo[bufnr].filetype == "json" then
				return
			end
			return {
				timeout_ms = 500,
				lsp_fallback = true,
			}
		end,
	},
}
