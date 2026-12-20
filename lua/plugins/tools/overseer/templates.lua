-- Task templates for overseer: bun and cabal.
local M = {}

local function project_root(markers)
    return vim.fs.root(0, markers) or vim.fn.getcwd()
end

local function bun_root()
    return project_root { "bun.lockb", "bun.lock", "package.json" }
end

local function cabal_root()
    return project_root {
        "cabal.project",
        "cabal.project.local",
        function(name) return name:match("%.cabal$") ~= nil end,
    }
end

local function package_scripts()
    local path = bun_root() .. "/package.json"
    if vim.fn.filereadable(path) == 0 then return {} end

    local ok, data = pcall(function()
        return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
    end)
    if not ok or type(data) ~= "table" or type(data.scripts) ~= "table" then return {} end

    local scripts = vim.tbl_keys(data.scripts)
    table.sort(scripts)
    return scripts
end

local function args_param()
    return { desc = "Extra arguments", type = "list", subtype = { type = "string" }, optional = true }
end

local function build_task(base_cmd, extra_arg, args, cwd)
    local cmd = vim.deepcopy(base_cmd)
    if extra_arg and extra_arg ~= "" then table.insert(cmd, extra_arg) end
    vim.list_extend(cmd, args or {})
    return { cmd = cmd, cwd = cwd, components = { "default" } }
end

local function simple_template(opts)
    return {
        name = opts.name,
        desc = opts.desc,
        tags = opts.tags,
        params = { args = args_param() },
        builder = function(params)
            return build_task(opts.cmd, nil, params.args, opts.root())
        end,
    }
end

local function bun_run_params()
    local scripts = package_scripts()
    local script = #scripts == 0
        and { desc = "Script", type = "string" }
        or { desc = "Script", type = "enum", choices = scripts }
    return { script = script, args = args_param() }
end

M.templates = {
    {
        name = "bun run",
        desc = "Run a package.json script with bun",
        tags = { "bun" },
        params = bun_run_params,
        builder = function(p) return build_task({ "bun", "run" }, p.script, p.args, bun_root()) end,
    },
    simple_template { name = "bun test", desc = "Run bun test", tags = { "bun" }, cmd = { "bun", "test" }, root = bun_root },
    simple_template { name = "bun install", desc = "Install dependencies with bun", tags = { "bun" }, cmd = { "bun", "install" }, root = bun_root },
    simple_template { name = "cabal build", desc = "Build the current cabal project", tags = { "cabal" }, cmd = { "cabal", "build" }, root = cabal_root },
    simple_template { name = "cabal test", desc = "Run the test suite of the current cabal project", tags = { "cabal" }, cmd = { "cabal", "test" }, root = cabal_root },
    {
        name = "cabal run",
        desc = "Run a cabal executable",
        tags = { "cabal" },
        params = { target = { desc = "Executable", type = "string", optional = true }, args = args_param() },
        builder = function(p) return build_task({ "cabal", "run" }, p.target, p.args, cabal_root()) end,
    },
}

return M
