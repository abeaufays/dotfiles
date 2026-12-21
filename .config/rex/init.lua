require("copy_path")
require("nvim-navigator")

rex.bind("ctrl+b>,", "client.tab.rename")
rex.bind("ctrl+b>f", "search_path")

-- Load local modules
local local_modules = assert(rex.exec({ "ls", "-1p", os.getenv("HOME") .. "/.config/rex/local" }))
assert(local_modules.ok, local_modules.stderr)

for name in local_modules.stdout:gmatch("([^\n]+)%.lua\n") do
	require("local." .. name)
end
