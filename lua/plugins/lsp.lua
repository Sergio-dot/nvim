return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"b0o/SchemaStore.nvim",
		},
		config = function()
			-- capabilities (cmp integration)
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

			------------------------------------------------------------------
			-- Go (gopls)
			------------------------------------------------------------------
			vim.lsp.config("gopls", {
				capabilities = capabilities,
				root_dir = function(bufnr, on_dir)
					local fname = vim.api.nvim_buf_get_name(bufnr)
					local root = vim.fs.root(fname, "go.work")
						or vim.fs.root(fname, "go.mod")
						or vim.fs.root(fname, ".git")
					on_dir(root)
				end,
				settings = {
					gopls = {
						["ui.vulncheck"] = "off",
						analyses = {
							unusedparams = true,
						},
						staticcheck = true,
						hints = {
							assignVariableTypes = false,
							compositeLiteralFields = false,
							compositeLiteralTypes = false,
							constantValues = false,
							functionTypeParameters = false,
							parameterNames = false,
							rangeVariableTypes = false,
						},
					},
				},
			})

			vim.lsp.enable("gopls")

			------------------------------------------------------------------
			-- Lua (lua-language-server)
			------------------------------------------------------------------
			vim.lsp.config("lua_ls", {
				capabilities = capabilities,
				settings = {
					Lua = {
						format = {
							enable = true,
						},
						diagnostics = {
							globals = { "vim" },
						},
						workspace = {
							library = vim.api.nvim_get_runtime_file("", true),
							checkThirdParty = false,
						},
					},
				},
			})

			vim.lsp.enable("lua_ls")

			------------------------------------------------------------------
			-- YAML (yamlls)
			------------------------------------------------------------------
			vim.lsp.config("yamlls", {
				capabilities = capabilities,
				settings = {
					yaml = {
						schemaStore = {
							-- You must disable built-in schemaStore support if you want to use
							-- schemaStore.nvim and its advanced features
							enable = false,
							-- Avoid TypeError: Cannot read property 'url' of undefined
							url = "",
						},
						schemas = require("schemastore").yaml.schemas(),
					},
				},
			})

			vim.lsp.enable("yamlls")

			------------------------------------------------------------------
			-- JSON (jsonls)
			------------------------------------------------------------------
			vim.lsp.config("jsonls", {
				capabilities = capabilities,
				settings = {
					json = {
						schemas = require("schemastore").json.schemas(),
						validate = { enable = true },
					},
				},
			})

			vim.lsp.enable("jsonls")

			------------------------------------------------------------------
			-- Terraform (terraformls + tflint)
			------------------------------------------------------------------
			vim.lsp.config("terraformls", {
				capabilities = capabilities,
				filetypes = { "terraform", "terraform-vars" },
				root_markers = { ".terraform", ".terraform.lock.hcl", ".git" },
			})

			vim.lsp.enable("terraformls")

			vim.lsp.config("tflint", {
				capabilities = capabilities,
				root_markers = { ".tflint.hcl", ".terraform", ".git" },
			})

			vim.lsp.enable("tflint")

			------------------------------------------------------------------
			-- Python (basedpyright: types/completion, ruff: linting)
			-- basedpyright bundles docs for builtins, which plain pyright lacks
			------------------------------------------------------------------
			vim.lsp.config("basedpyright", {
				capabilities = capabilities,
				-- Use the project's virtualenv when there is one and none is activated
				before_init = function(_, config)
					if vim.env.VIRTUAL_ENV or not config.root_dir then
						return
					end
					for _, name in ipairs({ ".venv", "venv" }) do
						local python = vim.fs.joinpath(config.root_dir, name, "bin", "python")
						if vim.fn.executable(python) == 1 then
							config.settings.python = { pythonPath = python }
							return
						end
					end
				end,
				settings = {
					basedpyright = {
						-- Handled by ruff
						disableOrganizeImports = true,
						analysis = {
							typeCheckingMode = "standard",
						},
					},
				},
			})

			vim.lsp.enable("basedpyright")

			vim.lsp.config("ruff", {
				capabilities = capabilities,
				on_attach = function(client)
					-- Leave hover to basedpyright
					client.server_capabilities.hoverProvider = false
				end,
			})

			vim.lsp.enable("ruff")

			-- END
		end,
	},
}
