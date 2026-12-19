local which_key_opts = {
    preset = "helix",
    delay = 280,
    layout = {
        spacing = 2,
    },
    icons = {
        mappings = true,
        colors = true,
    },
    show_help = false,
    show_keys = false,
    spec = {
        { "<leader>d", group = "Debug" },
        { "<leader>h", group = "Hunks / Help" },
        { "<leader>r", group = "Tasks" },
        { "<leader>s", group = "Search / Split" },
        { "<leader>t", group = "Tools / Terminal" },
        { "<leader>x", group = "Trouble" },
        { "gp", group = "Preview" },
        { "gs", group = "Surround" },
    },
}

return {
    { "folke/which-key.nvim", lazy = false,
    opts = which_key_opts },
}
