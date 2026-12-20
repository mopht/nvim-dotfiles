-- Discovers specs in lua/plugins/<category>/*.lua. Each file returns one spec
-- table or a list of specs. A spec's first element is its name or `owner/repo`;
-- `name` defaults to the trailing repo name and only needs to be set when it
-- differs from the Nix plugin `pname`.
-- A spec file directly in lua/plugins/ is an error.

local M = {}

local root = assert(
    vim.api.nvim_get_runtime_file("lua/plugins", false)[1],
    "load.registry: cannot find lua/plugins on runtimepath"
)

local specs = {}
local seen = {}

local function sorted_entries(path)
    local entries = {}
    for name, kind in vim.fs.dir(path) do
        entries[#entries + 1] = { name = name, type = kind }
    end
    table.sort(entries, function(a, b) return a.name < b.name end)
    return entries
end

local function src_name(src)
    local path = src:gsub("%.git$", ""):gsub("/+$", "")
    return path:match("([^/]+)$") or path
end

local function check_spec(entry, module)
    if type(entry) ~= "table" then
        error(("plugin spec %s: expected a table, got %s"):format(module, type(entry)), 0)
    end

    local id = entry.name or (type(entry[1]) == "string" and src_name(entry[1]) or nil)
    if type(id) ~= "string" or id == "" then
        error(("plugin spec %s: missing plugin name"):format(module), 0)
    end
    if seen[id] then
        error(("plugin spec %s: duplicate plugin %q"):format(module, id), 0)
    end

    seen[id] = true
    entry.name = id
end

local function load_spec(module)
    local ok, loaded = pcall(require, module)
    if not ok then
        error(("cannot load plugin spec %s: %s"):format(module, loaded), 0)
    end
    if type(loaded) ~= "table" then
        error(("plugin spec %s must return a table, got %s"):format(module, type(loaded)), 1)
    end

    if type(loaded[1]) == "string" or loaded.name then
        check_spec(loaded, module)
        specs[#specs + 1] = loaded
        return
    end

    for _, entry in ipairs(loaded) do check_spec(entry, module) end
    vim.list_extend(specs, loaded)
end

local function load_category(category)
    for _, file in ipairs(sorted_entries(root .. "/" .. category)) do
        if file.type == "file" and file.name:match("%.lua$") then
            load_spec(("plugins.%s.%s"):format(category, file.name:gsub("%.lua$", "")))
        end
    end
end

for _, entry in ipairs(sorted_entries(root)) do
    if entry.type == "directory" then
        load_category(entry.name)
    elseif entry.type == "file" and entry.name:match("%.lua$") then
        error(("plugin spec %s must live in a category directory, e.g. lua/plugins/editor/%s")
            :format(entry.name, entry.name), 0)
    end
end

M.plugins = specs

return M
