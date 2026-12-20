-- registry -> theme -> eager specs (already in mnw start/) -> lz.n (opt/)

local M = {}

local registry   = require "load.registry"
local spec       = require "load.spec"
local treesitter = require "config.treesitter"

M.plugins = registry.plugins

-- Split specs into the eager theme, remaining eager specs (already on rtp via
-- mnw's plugins.start), and lazy specs handed to lz.n (from mnw's plugins.opt).
local function collect(specs)
    local eager, lazy, theme = {}, {}, nil
    for i, p in ipairs(specs) do
        if p.colorscheme and not p.lazy then
            theme = theme or p
        elseif p.lazy then
            lazy[#lazy + 1] = spec.to_lz(p)
        else
            eager[#eager + 1] = { idx = i, spec = p }
        end
    end

    table.sort(eager, function(a, b)
        local pa, pb = a.spec.priority or 50, b.spec.priority or 50
        if pa ~= pb then return pa > pb end
        return a.idx < b.idx
    end)

    return eager, lazy, theme
end

local function apply_theme(theme)
    spec.apply_config(theme)

    local ok, err = pcall(vim.cmd.colorscheme, theme.colorscheme)
    if not ok then
        vim.notify(("load: cannot apply theme %q: %s"):format(theme.colorscheme, err), vim.log.levels.ERROR)
    end
end

function M.setup()
    local eager, lazy, theme = collect(M.plugins)

    -- theme first so subsequent plugins inherit its highlight groups
    if theme then apply_theme(theme) end

    -- eager plugins are already on runtimepath via mnw's plugins.start
    for _, item in ipairs(eager) do
        local p = item.spec
        spec.apply_config(p)
        if p.keys then spec.bind_actions(p.keys) end
    end

    -- lazy plugins live in mnw's plugins.opt and load via lz.n
    require("lz.n").load(lazy)

    -- treesitter
    treesitter.setup_folds()
    treesitter.auto_highlight()
end

return M
