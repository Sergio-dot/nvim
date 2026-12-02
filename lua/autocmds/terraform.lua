-- Terraform / OpenTofu / HCL support

-- Filetype detection. Neovim guesses `.tf` from content and falls back to
-- TinyFugue (`tf`) for empty/new files, so force terraform.
vim.filetype.add({
	extension = {
		tf = "terraform",
		tofu = "terraform",
		tfvars = "terraform-vars",
		tftest = "terraform",
		tfbackend = "hcl",
	},
	filename = {
		[".terraformrc"] = "hcl",
		["terraform.rc"] = "hcl",
	},
	pattern = {
		[".*%.tfstate"] = "json",
		[".*%.tfstate%.backup"] = "json",
	},
})

-- Run a terraform command in a floating toggleterm, from the buffer's directory
-- (i.e. the module the file belongs to). The terminal stays open on exit so the
-- output can be read; interactive prompts (apply/destroy) work as usual.
local function tf(args)
	return function()
		local ok, terminal = pcall(require, "toggleterm.terminal")
		local dir = vim.fn.expand("%:p:h")
		local cmd = "terraform " .. args
		if not ok then
			vim.cmd("split | terminal cd " .. vim.fn.shellescape(dir) .. " && " .. cmd)
			return
		end
		terminal.Terminal
			:new({
				cmd = cmd,
				dir = dir,
				direction = "float",
				close_on_exit = false,
				hidden = true,
			})
			:toggle()
	end
end

vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("TerraformSetup", { clear = true }),
	pattern = { "terraform", "terraform-vars", "hcl" },
	callback = function(args)
		local buf = args.buf
		vim.bo[buf].commentstring = "# %s"

		if vim.bo[buf].filetype == "hcl" then
			return
		end

		local function map(lhs, rhs, desc)
			vim.keymap.set("n", lhs, rhs, { buffer = buf, desc = "Terraform: " .. desc })
		end

		map("<leader>Ti", tf("init"), "Init")
		map("<leader>TI", tf("init -upgrade"), "Init (upgrade)")
		map("<leader>Tv", tf("validate"), "Validate")
		map("<leader>Tp", tf("plan"), "Plan")
		map("<leader>Ta", tf("apply"), "Apply")
		map("<leader>Td", tf("destroy"), "Destroy")
		map("<leader>Tf", tf("fmt -recursive"), "Format module (recursive)")
		map("<leader>To", tf("output"), "Output")
		map("<leader>Ts", tf("state list"), "State list")
		map("<leader>Tw", tf("workspace list"), "Workspace list")

		local wk_ok, wk = pcall(require, "which-key")
		if wk_ok and wk.add then
			wk.add({ { "<leader>T", group = "Terraform", buffer = buf } })
		end
	end,
})
