-- Keep the LSP client log small. Must run before any server starts.
local M = {}

local MAX_FILE_BYTES = 10 * 1024 * 1024
local MAX_ENTRY_BYTES = 2000

-- gopls dumps the whole `go mod tidy` output for every go.mod it can't tidy,
-- over and over, which used to grow the log by hundreds of MB.
local IGNORED = { "tidy: diagnosing file://" }

-- May be called from libuv callbacks: no vim.fn / vim.api in here.
local function format(level, ...)
	local log = vim.lsp.log
	if vim.log.levels[level] < log.get_level() then
		return nil
	end

	local parts = { string.format("[%s][%s]", level, os.date("%F %H:%M:%S")) }
	for i = 1, select("#", ...) do
		local arg = select(i, ...)
		local text = vim.inspect(arg, { newline = " ", indent = "" })
		for _, pattern in ipairs(IGNORED) do
			if text:find(pattern, 1, true) then
				return nil
			end
		end
		parts[#parts + 1] = text
	end

	local entry = table.concat(parts, "\t")
	if #entry > MAX_ENTRY_BYTES then
		entry = entry:sub(1, MAX_ENTRY_BYTES) .. " ... [truncated]"
	end
	return entry .. "\n"
end

function M.setup()
	local log = vim.lsp.log
	local path = log.get_filename()
	local stat = vim.uv.fs_stat(path)
	if stat and stat.size > MAX_FILE_BYTES then
		-- Empty it in place: other running instances keep appending to the same file
		local file = io.open(path, "w")
		if file then
			file:close()
		end
	end
	log.set_format_func(format)
end

return M
