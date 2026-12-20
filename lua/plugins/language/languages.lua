return {
    -- Dependency of idris2-nvim; loaded lazily on Idris2 buffers.
    { "MunifTanjim/nui.nvim", lazy = true, ft = { "idris2", "lidris2" } },

    -- The module is `idris2`, not `idris2-nvim`
    { "ShinKage/idris2-nvim", lazy = true, ft = { "idris2", "lidris2" },
    config = function()
        require("lz.n").trigger_load("nui.nvim")
        require("idris2").setup({})
    end },

    { "syaiful6/koka.nvim", lazy = true, ft = "koka" },

    { "mrcjkb/haskell-tools.nvim", lazy = false,
    config = function()
        vim.keymap.set("n", "<leader>he", "<cmd>Haskell hls evalAll<cr>", { desc = "Haskell evaluate all" })
    end },

    -- rustaceanvim is loaded via flake.nix plugins.start and self-configures via ftplugin.

    { "moonbit-community/moonbit.nvim", lazy = true,
    ft = "moonbit",
    -- also load for the json manifests, so mooncakes and the schema apply there
    event = { "BufRead moon.mod.json", "BufRead moon.pkg.json" },
    opts = {
        mooncakes = {
            virtual_text = true,
            use_local = true,
        },
        treesitter = {
            enabled = true,
            auto_install = true,
        },
        lsp = { native = true },
    } },
}
