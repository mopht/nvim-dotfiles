-- Files that trigger async direnv + LSP reloads on BufWritePost (config/direnv.lua)
local DIRENV_FILES = {
    [".envrc"] = true,
    ["flake.nix"] = true,
    ["flake.lock"] = true,
    ["shell.nix"] = true,
}

return {
    { "nvim-mini/mini.trailspace", lazy = true,
    event = { "BufEnter" }, opts = {},
    config = function()
        vim.api.nvim_create_user_command("StripWhitespace", function()
            require("mini.trailspace").trim()
        end, { desc = "Trim trailing whitespace" })
    end },

    { "folke/todo-comments.nvim", lazy = true, event = { "BufReadPost", "BufNewFile" },
    keys = {
        { "<leader>tt", mode = "n", action = function() vim.cmd "TodoLocList" end, desc = "Todo location list" },
    },
    opts = {} },

    { "okuuva/auto-save.nvim", lazy = true, event = { "InsertEnter" },
    opts = {
        condition = function(buf)
            local bo = vim.bo[buf]
            if bo.buftype ~= "" or bo.filetype == "gitcommit" then
                return false
            end
            local base = vim.fs.basename(vim.api.nvim_buf_get_name(buf))
            return not DIRENV_FILES[base]
        end,
    } },
}
