-- nvim-dap + nvim-dap-view. Adapters and configurations come from the language plugins.
return {
    { "mfussenegger/nvim-dap", lazy = true,
    cmd = {
        "DapContinue",
        "DapNew",
        "DapToggleBreakpoint",
        "DapClearBreakpoints",
        "DapToggleRepl",
        "DapStepOver",
        "DapStepInto",
        "DapStepOut",
        "DapPause",
        "DapTerminate",
        "DapDisconnect",
        "DapRestartFrame",
        "DapEval",
        "DapSetLogLevel",
        "DapShowLog",
    },
    keys = {
        { "<leader>db", mode = "n", action = function() require("dap").toggle_breakpoint() end, desc = "Toggle breakpoint" },
        { "<leader>dB", mode = "n", action = function() require("dap").set_breakpoint(vim.fn.input("Breakpoint condition: ")) end, desc = "Conditional breakpoint" },
        { "<leader>dc", mode = "n", action = function() require("dap").continue() end, desc = "Continue" },
        { "<leader>do", mode = "n", action = function() require("dap").step_over() end, desc = "Step over" },
        { "<leader>di", mode = "n", action = function() require("dap").step_into() end, desc = "Step into" },
        { "<leader>dO", mode = "n", action = function() require("dap").step_out() end, desc = "Step out" },
        { "<leader>dr", mode = "n", action = function() require("dap").repl.toggle() end, desc = "Toggle REPL" },
        { "<leader>dt", mode = "n", action = function() require("dap").terminate() end, desc = "Terminate" },
    } },

    { "igorlfs/nvim-dap-view", lazy = true,
    cmd = { "DapViewOpen", "DapViewClose", "DapViewToggle", "DapViewWatch" },
    keys = {
        { "<leader>dv", mode = "n", action = function() vim.cmd "DapViewToggle" end, desc = "Toggle DAP view" },
    },
    config = function()
        require("lz.n").trigger_load("nvim-dap")
        require("dap-view").setup({})
    end },
}
