-- LSP servers: name -> vim.lsp.config() overrides. Empty tables keep
-- nvim-lspconfig's defaults.
--
-- haskell-language-server is started by haskell-tools.nvim (ftplugin). Do not
-- enable it here: the second client starts without --lsp and exits.
-- idris2-lsp is started by idris2-nvim; moonbit-lsp is started by moonbit.nvim.
local servers = {
    clangd = {},
    nixd = {},
    lua_ls = {},
    ts_ls = {},
    -- ["scheme-lsp"] = {
    --     cmd = { "scheme-langserver", "-m", "disable" }, -- workaround: 2.0.3 thread-pool bug fixed in 2.1.10
    --     filetypes = { "scheme" },
    --     root_dir = function(bufnr, cb)
    --         local root = vim.fs.root(bufnr, { ".akku", "Akku.manifest", ".git" })
    --         cb(root or vim.fs.dirname(vim.api.nvim_buf_get_name(bufnr)))
    --     end,
    -- },
    ["scheme-lsp"] = {
        cmd = { "guile-lsp-server" },
        filetypes = { "scheme" },
    },
    prolog_ls = {
        cmd = {
            "swipl", "-g", "use_module(library(lsp_server))",
            "-g", "lsp_server:main", "-t", "halt", "--", "stdio",
        },
        filetypes = { "prolog" },
        root_markers = { ".git" },
    },
}

return {
    { "neovim/nvim-lspconfig", lazy = false,
    config = function() -- vim.lsp.config() / vim.lsp.enable()
        vim.diagnostic.config({
            virtual_text = { prefix = "■" },
            severity_sort = true,
            float = { source = true },
        })

        for name, overrides in pairs(servers) do
            if next(overrides) ~= nil then
                vim.lsp.config(name, overrides)
            end
            vim.lsp.enable(name)
        end
    end },

    -- Loaded at startup: blink.cmp requires the provider module when it sets up
    { "folke/lazydev.nvim", lazy = false,
    opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } } } },

    { "stevearc/conform.nvim", lazy = true,
    cmd = { "ConformInfo" },
    keys = {
        { "<leader>=", mode = "n", action = function()
            require("conform").format({ async = true })
        end, desc = "Format" },
    },
    opts = {
        formatters_by_ft = {
            lua = { "stylua" },
            nix = { "nixfmt" },
        },
        default_format_opts = {
            lsp_format = "fallback",
        },
    } },
}
