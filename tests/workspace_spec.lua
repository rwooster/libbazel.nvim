local Path = require('plenary.path')
local workspace = require('libbazel.workspace')

describe('libbazel.workspace', function()
    local tmpdir

    before_each(function()
        tmpdir = Path:new(vim.fn.tempname())
        tmpdir:mkdir({ parents = true })
    end)

    after_each(function()
        tmpdir:rm({ recursive = true })
    end)

    describe('find_root', function()
        it('finds WORKSPACE file', function()
            Path:new(tmpdir, 'WORKSPACE'):touch()
            Path:new(tmpdir, 'pkg'):mkdir()

            local root = workspace.find_root(Path:new(tmpdir, 'pkg'):absolute())
            assert.are.equal(tmpdir:absolute(), root)
        end)

        it('finds WORKSPACE.bazel file', function()
            Path:new(tmpdir, 'WORKSPACE.bazel'):touch()
            Path:new(tmpdir, 'pkg'):mkdir()

            local root = workspace.find_root(Path:new(tmpdir, 'pkg'):absolute())
            assert.are.equal(tmpdir:absolute(), root)
        end)

        it('finds MODULE.bazel file', function()
            Path:new(tmpdir, 'MODULE.bazel'):touch()
            Path:new(tmpdir, 'pkg'):mkdir()

            local root = workspace.find_root(Path:new(tmpdir, 'pkg'):absolute())
            assert.are.equal(tmpdir:absolute(), root)
        end)

        it('finds root from nested directory', function()
            Path:new(tmpdir, 'WORKSPACE'):touch()
            Path:new(tmpdir, 'a', 'b', 'c'):mkdir({ parents = true })

            local root = workspace.find_root(Path:new(tmpdir, 'a', 'b', 'c'):absolute())
            assert.are.equal(tmpdir:absolute(), root)
        end)

        it('returns nil when no workspace marker exists', function()
            Path:new(tmpdir, 'pkg'):mkdir()

            local root = workspace.find_root(Path:new(tmpdir, 'pkg'):absolute())
            assert.is_nil(root)
        end)
    end)

    describe('find_git_root', function()
        it('finds .git directory', function()
            Path:new(tmpdir, '.git'):mkdir()
            Path:new(tmpdir, 'src'):mkdir()

            local root = workspace.find_git_root(Path:new(tmpdir, 'src'):absolute())
            assert.are.equal(tmpdir:absolute(), root)
        end)

        it('returns nil when no .git exists', function()
            Path:new(tmpdir, 'src'):mkdir()

            local root = workspace.find_git_root(Path:new(tmpdir, 'src'):absolute())
            assert.is_nil(root)
        end)
    end)
end)
