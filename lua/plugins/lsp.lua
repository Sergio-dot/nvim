return {
	{
		"neovim/nvim-lspconfig",
		dependencies = {
			"SmiteshP/nvim-navic",
			"b0o/SchemaStore.nvim",
		},
		config = function()
			-- capabilities (cmp integration)
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			capabilities = require("cmp_nvim_lsp").default_capabilities(capabilities)

			-- Breadcrumbs (navic) attachment
			local navic_ok, navic = pcall(require, "nvim-navic")
			if navic_ok then
				vim.api.nvim_create_autocmd("LspAttach", {
					callback = function(args)
						local client = vim.lsp.get_client_by_id(args.data.client_id)
						if client and client.server_capabilities.documentSymbolProvider then
							navic.attach(client, args.buf)
						end
					end,
				})
			end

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
			-- TypeScript/JavaScript (vtsls)
			------------------------------------------------------------------
			vim.lsp.config("vtsls", {
				capabilities = capabilities,
				settings = {
					typescript = {
						updateImportsOnFileMove = { enabled = "always" },
						suggest = {
							completeFunctionCalls = false,
						},
						preferences = {
							jsxAttributeCompletionStyle = "auto",
							includePackageJsonAutoImports = "always",
						},
						inlayHints = {
							parameterNames = { enabled = "literals" },
							parameterTypes = { enabled = true },
							variableTypes = { enabled = true },
							propertyDeclarationTypes = { enabled = true },
							functionLikeReturnTypes = { enabled = true },
							enumMemberValues = { enabled = true },
						},
					},
				},
			})

			vim.lsp.enable("vtsls")

			------------------------------------------------------------------
			-- ESLint (eslint)
			------------------------------------------------------------------
			vim.lsp.config("eslint", {
				capabilities = capabilities,
				settings = {
					workingDirectories = { mode = "auto" },
				},
			})

			vim.lsp.enable("eslint")

			------------------------------------------------------------------
			-- Emmet (emmet_language_server)
			------------------------------------------------------------------
			vim.lsp.config("emmet_language_server", {
				capabilities = capabilities,
				filetypes = {
					"css",
					"eruby",
					"html",
					"javascript",
					"javascriptreact",
					"less",
					"sass",
					"scss",
					"pug",
					"typescriptreact",
				},
			})

			vim.lsp.enable("emmet_language_server")

			------------------------------------------------------------------
			-- Tailwind CSS (tailwindcss)
			------------------------------------------------------------------
			vim.lsp.config("tailwindcss", {
				capabilities = capabilities,
				filetypes = {
					"aspnetcorerazor",
					"astro",
					"astro-markdown",
					"blade",
					"clojure",
					"django-html",
					"htmldjango",
					"edge",
					"eelixir",
					"elixir",
					"ejs",
					"erb",
					"handlebars",
					"hbs",
					"hipe",
					"html",
					"html-eex",
					"heex",
					"jade",
					"leaf",
					"liquid",
					"markdown",
					"mdx",
					"mustache",
					"njk",
					"nunjucks",
					"php",
					"razor",
					"slim",
					"twig",
					"css",
					"less",
					"postcss",
					"sass",
					"scss",
					"stylus",
					"sugarss",
					"javascript",
					"javascriptreact",
					"reason",
					"rescript",
					"typescript",
					"typescriptreact",
					"vue",
					"svelte",
				},
			})

			vim.lsp.enable("tailwindcss")

			------------------------------------------------------------------
			-- Bash (bashls)
			------------------------------------------------------------------
			vim.lsp.config("bashls", {
				capabilities = capabilities,
			})

			vim.lsp.enable("bashls")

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

			-- END
		end,
	},
}
