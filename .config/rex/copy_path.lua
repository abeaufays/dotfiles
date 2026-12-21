-- AI-made
local function copy_to_clipboard(path)
	local commands = {
		{ "pbcopy" },
		{ "wl-copy" },
		{ "xclip", "-selection", "clipboard" },
		{ "xsel", "--clipboard", "--input" },
	}
	local last_error
	for _, command in ipairs(commands) do
		local result, err = rex.exec(command, { stdin = path, timeout = 5 })
		if result and result.ok then
			return
		end
		last_error = result and result.stderr or err
	end
	error("No clipboard command succeeded (pbcopy, wl-copy, xclip, xsel): " .. (last_error or "unknown error"), 0)
end

rex.action({
	name = "copy_path",
	title = "Copy Path",
	run = function()
		local terminal = "com.superlogical.terminal"
		local output, err = rex.block.call(terminal, "format", {
			format = "text",
			trim = true,
			unwrap = true,
			max_bytes = 524288,
		})
		if not output then
			error(err, 0)
		end

		local chunks = { output.content }
		local offset = #output.content
		while output.id do
			local part, read_err = rex.block.call(terminal, "blob_read", {
				id = output.id,
				offset = offset,
				max_bytes = 524288,
			})
			if not part then
				error(read_err, 0)
			end
			if part.data == "" and not part.eof then
				error("Could not read scrollback", 0)
			end
			chunks[#chunks + 1] = part.data
			offset = offset + #part.data
			if part.eof then
				break
			end
		end

		local matches = {}
		-- Rex unwraps Neovim rows but keeps the blank line-number gutter.
		local text = table.concat(chunks):gsub("[^\n]+", function(line)
			local gutter = line:match("^( *%d+   )")
			if gutter then
				return line:gsub("(%S)" .. string.rep(" ", #gutter) .. "(%S)", "%1%2")
			end
			return line
		end)
		for word in text:gmatch("[A-Za-z0-9_.~/%-]+") do
			local path = word:match("[A-Za-z0-9_.~/%-]+/[A-Za-z0-9_.~/%-]+")
				or word:match("[A-Za-z0-9_.~/%-]+%.[A-Za-z0-9]+")
			if path then
				matches[#matches + 1] = path
			end
		end

		local items, seen = {}, {}
		for i = #matches, 1, -1 do
			local path = matches[i]
			if not seen[path] then
				seen[path] = true
				items[#items + 1] = path
				if #items == 2000 then
					break
				end
			end
		end

		if #items == 0 then
			return
		end
		local path, why, detail = rex.ui.pick({ title = "Copy path", placeholder = "Filter paths", items = items })
		if not path then
			if why and why ~= "cancelled" then
				error(detail or why, 0)
			end
			return
		end
		copy_to_clipboard(path)
	end,
})

local viewer = [=[
local text = table.concat(vim.api.nvim_buf_get_lines(0, 0, -1, false), "\n")
local word = "[%w_.~/-]+"
local function join_path(left, gap, right)
	if not gap:find("\n") and #gap == 1 then return nil end
	local path = left .. right
	if vim.uv.fs_stat(vim.fn.expandcmd(path)) then
		return path
	end
end
text = text:gsub("%f[%w_.~/-]([%w_.~/-]*[/.][%w_.~/-]*)(%s+)(" .. word .. ")", join_path)
vim.api.nvim_buf_set_lines(0, 0, -1, false, vim.split(text, "\n", { plain = true }))
vim.opt_local.modifiable = false
vim.opt.hlsearch = true
vim.fn.setreg("/", [[\v[a-zA-Z0-9_.~/\-]+(/[a-zA-Z0-9_.~/\-]*[a-zA-Z0-9_~/\-]|\.[a-zA-Z0-9]+)(:\d+)?]])
vim.v.searchforward = 0
vim.cmd("normal! G$")
vim.fn.search(vim.fn.getreg("/"), "bcw")
vim.keymap.set("n", "q", "<cmd>quit!<CR>")
vim.keymap.set("n", "y", "gny", { remap = true })
vim.keymap.set({ "n", "x" }, "<CR>", "y", { remap = true })
vim.keymap.set("x", "y", function()
	vim.cmd('normal! "zy')
	if vim.fn.has("clipboard") == 0 then error("No clipboard provider available") end
	local path = vim.fn.getreg("z"):gsub("%s+", "")
	if vim.fn.setreg("+", path) == 0 then
		vim.cmd("quit!")
	end
end)
]=]

rex.action({
	name = "search_path",
	title = "Search Paths in Neovim",
	run = function(ctx)
		local command = {
			"sh", "-c", [[
				"$HOME/.local/bin/rex" capture -s "$1" -b "$2" --trim --unwrap |
					"$HOME/.nix-profile/bin/nvim" -u NONE -i NONE -n --cmd "set nomodeline" -c "$3" -
				"$HOME/.local/bin/rex" block focus -s "$1" "$2"
			]],
			"search_path", ctx.session_id, ctx.block_id, "lua " .. viewer,
		}
		local layer, err = rex.session.new_layer({
			bounds = { 0.05, 0.05, 0.9, 0.9 },
			focus = true,
			layout = rex.layout.block({
				flavor = "com.superlogical.terminal.shell",
				options = { command = command },
			}),
		})
		assert(layer, err)
	end,
})

rex.bind("cmd+shift+f", "search_path")
