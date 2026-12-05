-- Reload direnv's environment for the current project and restart LSP so it
-- picks up the new PATH. A GUI launched from the app menu does not inherit
-- the project's devShell.
local ROOT = vim.fs.normalize(vim.fn.expand("~/Project"))
local has_direnv = vim.fn.executable("direnv") == 1
local last_root
local running = false
local queued
local queued_force

local function under_project(dir)
    return dir == ROOT or dir:sub(1, #ROOT + 1) == ROOT .. "/"
end

local function inside(root, dir)
    return dir == root or dir:sub(1, #root + 1) == root .. "/"
end

-- direnv loads the nearest .envrc; exporting from that directory keeps every
-- file in the project on the same environment instead of one export per subdir
local function envrc_root(dir)
    return vim.fs.root(dir, ".envrc")
end

local function apply(env)
    local changed = false
    for k, v in pairs(env) do
        -- direnv reports removed variables as null
        if v == vim.NIL then
            if vim.env[k] ~= nil then
                vim.env[k] = nil
                changed = true
            end
        elseif type(v) == "string" and vim.env[k] ~= v then
            vim.env[k] = v
            -- DIRENV_* bookkeeping changes on every export; it does not
            -- affect the environment the LSP clients see
            if k:sub(1, 7) ~= "DIRENV_" then changed = true end
        end
    end
    return changed
end

local function restart_lsp(root)
    if vim.fn.exists(":lsp") == 2 then
        -- only restart clients that work on buffers inside this project
        local names = {}
        for _, client in ipairs(vim.lsp.get_clients()) do
            for buf in pairs(client.attached_buffers) do
                local name = vim.api.nvim_buf_get_name(buf)
                if name ~= "" and inside(root, vim.fs.normalize(vim.fs.dirname(name))) then
                    names[client.name] = true
                    break
                end
            end
        end
        for name in pairs(names) do
            pcall(vim.cmd, "lsp restart " .. name)
        end
    elseif vim.fn.exists(":LspRestart") == 2 then
        pcall(vim.cmd, "LspRestart")
    end
end

local function export(root)
    running = true
    vim.system({ "direnv", "export", "json" }, { cwd = root, text = true }, function(res)
        -- the callback runs in a fast event context; vim.env needs the main loop
        vim.schedule(function()
            running = false
            if res.code == 0 and res.stdout and res.stdout ~= "" then
                local ok, env = pcall(vim.json.decode, res.stdout)
                if ok and type(env) == "table" and apply(env) then
                    restart_lsp(root)
                end
            end
            if queued then
                local next_root, force = queued, queued_force
                queued, queued_force = nil, nil
                if force or next_root ~= root then export(next_root) end
            end
        end)
    end)
end

local function maybe_export(root, force)
    if not has_direnv or not root then
        return
    end
    if root == last_root and not force then
        return
    end
    last_root = root
    if running then
        queued = root
        queued_force = queued_force or force
        return
    end
    export(root)
end

local group = vim.api.nvim_create_augroup("DirenvProjectEnv", { clear = true })

vim.api.nvim_create_autocmd("DirChanged", {
    group = group,
    callback = function()
        local root = envrc_root(vim.fs.normalize(vim.fn.getcwd()))
        if root then maybe_export(root) end
    end,
})

vim.api.nvim_create_autocmd("BufEnter", {
    group = group,
    callback = function()
        if vim.bo.buftype ~= "" then return end
        local name = vim.api.nvim_buf_get_name(0)
        if name == "" then return end
        local dir = vim.fs.normalize(vim.fs.dirname(name))
        if not under_project(dir) then return end
        local root = envrc_root(dir)
        if root then maybe_export(root) end
    end,
})

-- direnv re-exports when these files change; refresh without changing directory
vim.api.nvim_create_autocmd("BufWritePost", {
    group = group,
    pattern = { ".envrc", "flake.nix", "flake.lock", "shell.nix" },
    callback = function()
        local name = vim.api.nvim_buf_get_name(0)
        if name == "" then return end
        local root = envrc_root(vim.fs.normalize(vim.fs.dirname(name)))
        if not root then return end
        last_root = nil
        maybe_export(root, true)
    end,
})
