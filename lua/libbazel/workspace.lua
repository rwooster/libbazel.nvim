local Path = require('plenary.path')

local M = {}

local workspace_markers = { 'WORKSPACE', 'WORKSPACE.bazel', 'MODULE.bazel' }

--- Find the Bazel workspace root by searching upward for WORKSPACE or MODULE.bazel.
--- @param path string Starting file or directory path
--- @return string|nil Absolute path to the workspace root directory, or nil
function M.find_root(path)
    for _, name in ipairs(workspace_markers) do
        local found = Path:new(path):find_upwards(name)
        if found then
            return found:parent():absolute()
        end
    end
    return nil
end

--- Find the git repository root by searching upward for .git.
--- @param path string Starting file or directory path
--- @return string|nil Absolute path to the git root directory, or nil
function M.find_git_root(path)
    local found = Path:new(path):find_upwards('.git')
    if found then
        return found:parent():absolute()
    end
    return nil
end

return M
