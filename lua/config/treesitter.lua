-- Treesitter highlight, indent and folds.

local M = {}

-- Highlighting forces a full parse of the buffer during redraw (~200 ms for
-- 2k lines, ~400 ms for 20k lines). Above this size highlighting and treesitter
-- indent are off; folds stay on, since they only parse around the viewport.
local MAX_LINES = 10000

local function stop_highlighter(buf)
    if vim.api.nvim_buf_is_valid(buf) and vim.treesitter.highlighter.active[buf] then
        pcall(vim.treesitter.stop, buf)
    end
end

local function disable_large(buf)
    vim.b[buf].ts_large = true
    -- nvim 0.12's own ftplugins (lua, markdown, help, query) start highlighting
    -- before this autocmd runs, so stop immediately and once more next tick
    stop_highlighter(buf)
    vim.schedule(function() stop_highlighter(buf) end)

    if vim.bo[buf].indentexpr:find("nvim-treesitter", 1, true) then
        vim.bo[buf].indentexpr = ""
    end
end

local function attach(buf)
    if vim.bo[buf].buftype ~= "" then return end
    local ft = vim.bo[buf].filetype
    if ft == "" then return end

    if vim.api.nvim_buf_line_count(buf) > MAX_LINES then
        disable_large(buf)
        return
    end

    local lang = vim.treesitter.language.get_lang(ft)
    if not lang then return end

    if not vim.treesitter.highlighter.active[buf] then
        if not pcall(vim.treesitter.start, buf, lang) then return end
    end

    -- only languages with an indent query get indentexpr
    local ok, query = pcall(vim.treesitter.query.get, lang, "indents")
    if ok and query then
        vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
    end
end

function M.setup_folds()
    vim.opt.foldmethod = "expr"
    vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
    vim.opt.foldlevel = 99
end

function M.auto_highlight()
    vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "FileType" }, {
        group = vim.api.nvim_create_augroup("TreesitterAutoHighlight", { clear = true }),
        callback = function(ev) attach(ev.buf) end,
        desc = "start treesitter highlighting and indent",
    })
end

return M
