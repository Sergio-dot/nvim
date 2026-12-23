return {
	{
		"williamboman/mason.nvim",
		config = true,
	},
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = { "williamboman/mason.nvim" },
		opts = {
			ensure_installed = {
				-- language servers (enabled in lsp.lua)
				"gopls",
				"json-lsp",
				"yaml-language-server",
				"lua-language-server",
				"terraform-ls",
				"tflint",
				"basedpyright",
				"ruff", -- also the python formatter
				-- formatters (used in formatting.lua)
				"goimports",
				"gofumpt",
				"prettier",
				"stylua",
			},
		},
	},
}
