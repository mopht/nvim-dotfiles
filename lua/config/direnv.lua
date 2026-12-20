-- Reload direnv's environment for the current project and restart LSP so it
-- picks up the new PATH. A GUI launched from the app menu does not inherit
-- the project's devShell.
local ROOT = vim.fs.normalize(vim.fn.expand("~/Project"))
local has_direnv = vim.fn.executable("direnv") == 1
local last_root
local running = false
local queued
local queued_force

local function inside(root, dir)
    return dir == root or dir:sub(1, #root + 1) == root .. "/"
end

local function envrc_root(dir)
    return vim.fs.root(dir, ".envrc")
end

local function apply_var(k, v)
    if v == vim.NIL then
        if vim.env[k] == nil then return false end
        vim.env[k] = nil
        return true
    end
    if type(v) ~= "string" or vim.env[k] == v then return false end
    vim.env[k] = v
    -- DIRENV_* bookkeeping changes on every export and does not affect LSPs
    return k:sub(1, 7) ~= "DIRENV_"
end

local function apply(env)
    local changed = false
    for k, v in pairs(env) do
        if apply_var(k, v) then changed = true end
    end
    return changed
end

local function client_in_root(client, root)
    for buf in pairs(client.attached_buffers) do
        local name = vim.api.nvim_buf_get_name(buf)
        if name ~= "" and inside(root, vim.fs.normalize(vim.fs.dirname(name))) then
            return true
        end
    end
    return false
end

local function restart_lsp(root)
    local names = {}
    for _, client in ipairs(vim.lsp.get_clients()) do
        if client_in_root(client, root) then
            names[client.name] = true
        end
    end
    for name in pairs(names) do
        pcall(vim.cmd, "lsp restart " .. name)
    end
end

local export

local function on_export(root, res)
    running = false
    if res.code == 0 and res.stdout and res.stdout ~= "" then
        local ok, env = pcall(vim.json.decode, res.stdout)
        if ok and type(env) == "table" and apply(env) then
            restart_lsp(root)
        end
    end

    if not queued then return end
    local next_root, force = queued, queued_force
    queued, queued_force = nil, nil
    if force or next_root ~= root then export(next_root) end
end

export = function(root)
    running = true
    vim.system({ "direnv", "export", "json" }, { cwd = root, text = true }, function(res)
        -- vim.env needs the main loop
        vim.schedule(function() on_export(root, res) end)
    end)
end

local function maybe_export(root, force)
    if not has_direnv or not root then return end
    if root == last_root and not force then return end
    last_root = root
    if running then
        queued = root
        queued_force = queued_force or force
        return
    end
    export(root)
end

local function buf_dir()
    local name = vim.api.nvim_buf_get_name(0)
    if name == "" then return nil end
    return vim.fs.normalize(vim.fs.dirname(name))
end

local group = vim.api.nvim_create_augroup("DirenvProjectEnv", { clear = true })

vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
        maybe_export(envrc_root(vim.fs.normalize(vim.fn.getcwd())))
    end,
})

vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function()
        if vim.bo.buftype ~= "" then return end
        local dir = buf_dir()
        if not dir or not inside(ROOT, dir) then return end
        maybe_export(envrc_root(dir))
    end,
})

-- direnv re-exports when these files change; refresh without changing directory
vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = { ".envrc", "flake.nix", "flake.lock", "shell.nix" },
    callback = function()
        local dir = buf_dir()
        local root = dir and envrc_root(dir)
        if not root then return end
        last_root = nil
        maybe_export(root, true)
    end,
})
