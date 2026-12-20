-- Resize the explorer split to fit the widest visible line.
local function explorer_resize_to_widest(picker)
    local snack_win = picker.list and picker.list.win
    if not (snack_win and snack_win.win and vim.api.nvim_win_is_valid(snack_win.win)) then
        return
    end

    local max_width = 0
    for _, line in ipairs(vim.api.nvim_buf_get_lines(snack_win.buf, 0, -1, false)) do
        max_width = math.max(max_width, vim.api.nvim_strwidth(line))
    end

    local width = math.min(math.max(max_width + 4, 19), math.max(vim.o.columns - 10, 19))
    pcall(vim.api.nvim_win_set_width, snack_win.win, width)
end

local scroll_opts = {
    animate = { duration = { step = 10, total = 200 }, easing = "linear" },
    animate_repeat = { delay = 100, duration = { step = 5, total = 50 }, easing = "linear" },
}

local indent_opts = {
    enabled = true,
    scope = { enabled = true },
    chunk = {
        enabled = true,
        char = { corner_top = "╭", corner_bottom = "╰" },
    },
}

local explorer_source = {
    layout = {
        preset = "sidebar",
        preview = false,
        cycle = false,
        layout = { width = 19, min_width = 19, max_width = 999, height = 0, position = "left" },
    },
    actions = { resize_to_widest = explorer_resize_to_widest },
    win = { list = { keys = { e = "resize_to_widest" } } },
}

local picker_opts = {
    enabled = true,
    layout = { preset = "default", layout = { width = 0.85, min_width = 70 } },
    sources = { explorer = explorer_source },
}

local zen_opts = {
    enabled = true,
    -- zen-mode.nvim used to strip the gutters, keep that look
    win = { wo = { number = false, relativenumber = false, signcolumn = "no", foldcolumn = "0" } },
}

local snacks_opts = {
    notifier = { enabled = true },
    scroll = scroll_opts,
    -- Oil owns directory buffers; keep explorer's BufEnter hook off (`<leader>e` still opens it).
    explorer = { enabled = false, replace_netrw = false },
    bigfile = { enabled = true },
    -- Off so startup does not force an early redraw alongside config/treesitter.lua.
    quickfile = { enabled = false },
    -- Keep image buffers via BufReadCmd, skip BufReadPre scan of queries/*/images.scm.
    image = { enabled = true, doc = { enabled = false } },
    lazygit = { enabled = true },
    words = { enabled = true },
    indent = indent_opts,
    picker = picker_opts,
    terminal = { win = { style = "terminal" } },
    zen = zen_opts,
    dim = { enabled = true },
}

-- Keep the commands of zen-mode.nvim and twilight.nvim.
local function focus_commands()
    local snacks = require("snacks")
    local function toggle_dim()
        if snacks.dim.enabled then snacks.dim.disable() else snacks.dim.enable() end
    end

    vim.api.nvim_create_user_command("ZenMode", function() snacks.zen() end, { desc = "Toggle zen mode" })
    vim.api.nvim_create_user_command("Twilight", toggle_dim, { desc = "Toggle dimming outside the scope" })
    vim.api.nvim_create_user_command("TwilightEnable", snacks.dim.enable, { desc = "Dim outside the scope" })
    vim.api.nvim_create_user_command("TwilightDisable", snacks.dim.disable, { desc = "Stop dimming" })
end

local function sn() return require("snacks") end

return {
    {
        "folke/snacks.nvim",
        lazy = false,
        priority = 1000,
        keys = {
            { "<leader>e",       action = function() sn().explorer() end,                    desc = "Toggle explorer" },
            { "<leader><space>", action = function() sn().picker.smart() end,                desc = "Smart Find Files" },
            { "<leader>f",       action = function() sn().picker.files() end,                desc = "Find Files" },
            { "<leader>g",       action = function() sn().picker.grep() end,                 desc = "Live Grep" },
            { "<leader>b",       action = function() sn().picker.buffers() end,              desc = "Find Buffers" },
            { "<leader>hh",      action = function() sn().picker.help() end,                 desc = "Help Tags" },
            { "<leader>sr",      action = function() sn().picker.resume() end,               desc = "Resume Search" },
            { "<leader>sd",      action = function() sn().picker.diagnostics() end,          desc = "Diagnostics" },
            { "<leader>ss",      action = function() sn().picker.lsp_symbols() end,          desc = "LSP Symbols" },
            { "<leader>sS",      action = function() sn().picker.lsp_workspace_symbols() end, desc = "Workspace Symbols" },
            { "]]",              action = function() sn().words.jump(vim.v.count1) end,      desc = "Next Reference" },
            { "[[",              action = function() sn().words.jump(-vim.v.count1) end,     desc = "Prev Reference" },
            { "<F8>",            action = function() sn().terminal.toggle(nil, { win = { position = "bottom", height = 9 } }) end, desc = "Toggle terminal" },
            { "<leader>tn",      action = function() sn().terminal.toggle("nu", { win = { position = "float", width = 0.8, height = 0.8 } }) end, desc = "Nushell" },
            { "<leader>tm",      action = function() sn().lazygit() end,                     desc = "Lazygit" },
        },
        opts = snacks_opts,
        config = focus_commands,
    },
}
