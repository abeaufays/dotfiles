return {
    'TheNoeTrevino/haunt.nvim',
    -- default config: change to your liking, or remove it to use defaults
    ---@class HauntConfig
    opts = {
        sign = '󱙝',
        sign_hl = 'DiagnosticInfo',
        virt_text_hl = 'HauntAnnotation', -- links to DiagnosticVirtualTextHint
        annotation_prefix = ' 󰆉 ',
        line_hl = nil,
        virt_text_pos = 'above',
        data_dir = nil,
        per_branch_bookmarks = false,
        picker = 'snacks', -- "auto", "snacks", "telescope", or "fzf"
        picker_keys = { -- picker agnostic, we got you covered
            delete = { key = 'd', mode = { 'n' } },
            edit_annotation = { key = 'a', mode = { 'n' } },
        },
    },
    -- recommended keymaps, with a helpful prefix alias
    init = function()
        local haunt = require 'haunt.api'
        local haunt_picker = require 'haunt.picker'
        local map = vim.keymap.set
        local prefix = '<leader>h'

        -- annotations
        map('n', prefix .. 'a', function()
            haunt.annotate()
        end, { desc = '[A]nnotate' })

        map('n', prefix .. 't', function()
            haunt.toggle_annotation()
        end, { desc = '[T]oggle annotation' })

        map('n', prefix .. 'T', function()
            haunt.toggle_all_lines()
        end, { desc = '[T]oggle all annotations' })

        map('n', prefix .. 'd', function()
            haunt.delete()
        end, { desc = '[D]elete bookmark' })

        map('n', prefix .. 'D', function()
            haunt.clear_all()
        end, { desc = '[D]elete all bookmarks' })

        local function current_note()
            return require('haunt.store').get_innermost_bookmark(vim.fn.expand '%:p', vim.fn.line '.')
        end

        local function set_title(item)
            item.title = (item.note or ''):gsub('\\n', '\n'):match '^[^\n]*'
            item.title_key = vim.fn.tolower(item.title)
        end

        local function by_title(a, b)
            if a.title_key == b.title_key then
                return a.idx < b.idx
            end
            return a.title_key < b.title_key
        end

        local last_id
        local function jump_to_note(note)
            require('haunt.picker.utils').jump_to_bookmark(note)
            last_id = note.id
        end

        local function move_note(opts)
            local notes = haunt.get_bookmarks()
            if #notes == 0 then
                return vim.notify('No agent notes', vim.log.levels.INFO)
            end
            for i, note in ipairs(notes) do
                note.idx = i
                set_title(note)
            end
            table.sort(notes, by_title)

            local index = opts.forward and 0 or 1
            for i, note in ipairs(notes) do
                if note.id == last_id then
                    index = i
                    break
                end
            end
            local step = opts.forward and 1 or -1
            jump_to_note(notes[(index - 1 + step) % #notes + 1])
        end

        local function start_move(forward)
            -- Only explicit jumps re-anchor at the cursor. Repeats follow the last jump.
            local note = current_note()
            if note then
                last_id = note.id
            end
            local repeat_move = require 'nvim-treesitter-textobjects.repeatable_move'
            repeat_move.make_repeatable_move(move_note) { forward = forward }
        end

        map('n', ']n', function()
            start_move(true)
        end, { desc = 'Next agent note' })

        map('n', '[n', function()
            start_move(false)
        end, { desc = 'Previous agent note' })

        -- yank note
        local function yank_bookmark()
            local mark = current_note()
            if not mark then
                return vim.notify('No bookmark under cursor', vim.log.levels.WARN)
            end
            local ref = ('%s:%d'):format(vim.fn.expand '%:.', mark.line)
            if mark.end_line then
                ref = ref .. '-' .. mark.end_line
            end
            vim.fn.setreg('+', mark.note and ref .. ' ' .. mark.note or ref)
        end

        map('n', prefix .. 'y', yank_bookmark, { desc = '[Y]ank bookmark reference' })

        -- picker
        local function reload_agent_notes()
            -- Merge local position changes before reload discards the extmarks.
            if not haunt.save() then
                return false
            end
            haunt.reload()
            return true
        end

        local function show_bookmarks()
            if reload_agent_notes() then
                haunt_picker.show {
                    title = 'Agent Notes',
                    layout = { preset = 'vertical', layout = { width = 0.9 } },
                    matcher = { sort_empty = true },
                    sort = by_title,
                    transform = set_title,
                    confirm = function(picker, item)
                        if item then
                            picker:close()
                            jump_to_note(item)
                        end
                    end,
                    format = function(item, picker)
                        local align = Snacks.picker.util.align
                        local width = vim.api.nvim_win_get_width(picker.list.win.win)
                        local number, title = item.title:match '^(%d%d?)%s+(.+)$'
                        local icon, color = Snacks.util.icon(item.filename, 'file')
                        local lines = require('haunt.picker.utils').line_label(item.line, item.end_line)
                        local file_width = math.min(22, math.floor(width / 4))
                        -- Reserve space for the picker cursor, number, icon and line range.
                        local title_width = math.max(1, width - file_width - 22)
                        return {
                            { align(number, 3), 'Number' },
                            { align(title or item.title, title_width, { truncate = true }) },
                            { '  ' .. vim.trim(icon) .. ' ', color },
                            { align(item.filename, file_width, { truncate = true }), 'SnacksPickerComment' },
                            { align(lines, 10, { align = 'right' }), 'SnacksPickerComment' },
                        }
                    end,
                }
            end
        end

        map('n', '<leader>fh', show_bookmarks, { desc = 'bookmarks from [H]aunt' })
        map('n', prefix .. 'f', show_bookmarks, { desc = '[F]ind bookmarks' })

        -- agent notes
        local function add_agent_note(cmd)
            local path, lines, note = cmd.args:match '^(.-):([%d-]+)%s+(%S.*)$'
            assert(lines, 'Usage: AgentNote path:line[-end] note')
            local first, last = lines:match '^(%d+)%-(%d+)$'
            first, last = tonumber(first or lines), tonumber(last or lines)
            assert(first and first > 0 and first <= last, 'Invalid line range')
            path = vim.fs.normalize(path)
            assert(vim.fn.filereadable(path) == 1, 'Cannot read ' .. path)
            local buf = vim.fn.bufadd(path)
            vim.fn.bufload(buf)
            assert(last <= vim.api.nvim_buf_line_count(buf), 'Line past end of file')
            vim.api.nvim_buf_call(buf, function()
                assert(haunt.annotate(note, { line1 = first, line2 = last }), 'Could not add agent note')
            end)
        end

        local function list_agent_notes()
            local notes = {}
            for _, mark in ipairs(haunt.get_bookmarks()) do
                table.insert(notes, {
                    id = mark.id,
                    file = vim.fn.fnamemodify(mark.file, ':.'),
                    line = mark.line,
                    end_line = mark.end_line,
                    note = mark.note,
                })
            end
            local json = vim.json.encode(notes)
            if #vim.api.nvim_list_uis() == 0 then
                io.write(json, '\n')
            else
                print(json)
            end
        end

        local function delete_agent_note(cmd)
            assert(haunt.delete_by_id(cmd.args), 'Could not delete agent note ' .. cmd.args)
        end

        vim.api.nvim_create_user_command('AgentNote', add_agent_note, { nargs = '+' })
        vim.api.nvim_create_user_command('AgentNoteList', list_agent_notes, {})
        vim.api.nvim_create_user_command('AgentNoteDelete', delete_agent_note, { nargs = 1 })
        vim.api.nvim_create_user_command('AgentNoteReload', reload_agent_notes, {})
    end,
}
