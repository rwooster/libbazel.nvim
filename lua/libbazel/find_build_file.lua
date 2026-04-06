local Path = require('plenary.path')
local workspace = require('libbazel.workspace')

local default_build_files = { 'BUILD.bazel', 'BUILD' }

--- Resolve boundary mode to an absolute path.
--- @param path string Starting file or directory path
--- @param boundary? string|false 'git', 'workspace', an absolute path, or false/nil
--- @return string|nil
local function resolve_boundary(path, boundary)
    if boundary == 'git' then
        return workspace.find_git_root(path)
    elseif boundary == 'workspace' then
        return workspace.find_root(path)
    elseif type(boundary) == 'string' then
        return boundary
    end
    return nil
end

--- Find the nearest BUILD file by walking up from a path.
--- @param path string Starting file or directory path
--- @param boundary? string|false 'git' | 'workspace' | absolute path | false (default: filesystem root)
--- @param build_files? string[] Filenames to look for (default: {'BUILD.bazel', 'BUILD'})
--- @return string|nil Absolute path to the BUILD file, or nil
return function(path, boundary, build_files)
    build_files = build_files or default_build_files
    local boundary_path = resolve_boundary(path, boundary)

    local dir = Path:new(path):parent()
    while true do
        local dir_abs = dir:absolute()
        for _, name in ipairs(build_files) do
            local candidate = dir:joinpath(name)
            if candidate:exists() then
                return candidate:absolute()
            end
        end
        if dir_abs == boundary_path or dir_abs == '/' then
            break
        end
        dir = dir:parent()
    end
    return nil
end
