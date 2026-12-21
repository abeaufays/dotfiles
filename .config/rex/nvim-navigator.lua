-- Taken from https://brojonat.com/posts/rex-getting-started/

local terminal = "com.superlogical.terminal"

-- Same set as tmux's is_vim regex: g?(view|n?vim?x?)(diff)?
local function is_vim_name(name)
	name = (name or ""):match("[^/]*$"):gsub("^g", ""):gsub("diff$", "")
	return name == "view" or name:match("^n?vim?x?$") ~= nil
end

local function is_vim(block_id)
	local p = rex.block.call(terminal, "process", { block_id = block_id })

	local fg = p and p.foreground
	if not fg then
		return false
	end

	if fg.name == "tuicr" then
		-- tuicr stays the foreground process while its editor reads the terminal.
		local editor = rex.exec({ "pgrep", "-P", tostring(fg.pid), "-x", "g?(view|n?vim?x?)(diff)?" }, { timeout = 1 })
		return editor ~= nil and editor.ok
	end

	return is_vim_name(fg.argv0) or is_vim_name(fg.name)
end

local function navigate(direction)
	return function(ctx)
		if is_vim(ctx.block_id) then
			return false
		end -- send the key to Vim
		rex.session.focus_direction({ direction = direction })
		return true
	end
end

rex.bind("ctrl+h", navigate("left"))
rex.bind("ctrl+j", navigate("down"))
rex.bind("ctrl+k", navigate("up"))
rex.bind("ctrl+l", navigate("right"))
