The User uses Neovim with Haunt, a plugin that adds text next to code.
The User wont add Haunt annotation himself.

This file tells you how to manage those annotations to communicate with the User on the code directly.

# Manage Haunt notes

Run from the project directory so headless Neovim uses the project's Haunt notes.

```sh
~/.config/scripts/agent-note list
~/.config/scripts/agent-note nvim/init.lua:8 "Loads global mark mappings"
~/.config/scripts/agent-note nvim/init.lua:10-17 'Highlights yanked text.\nAdjust the timeout here.'
~/.config/scripts/agent-note delete "$id"
~/.config/scripts/agent-note reload
```

`list` returns a JSON array with each note's ID, relative file path, starting line, optional end line and text.
Use the exact ID from that project's list to delete one note.

Once you add some notes, you're also in charge of updating them if the code moves or deleting them once they become irrelevant.

Run `reload` once after adding, updating or deleting notes. It refreshes matching Neovim panes in the current Rex tab when available.

The picker shows only the first line of each note and sorts them alphabetically.
When reading order matters, prefix titles with `01`, `02`, and so on.
For longer notes, use the first line as a short summary and put details on subsequent lines.
