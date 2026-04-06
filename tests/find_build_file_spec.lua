local Path = require('plenary.path')
local find_build_file = require('libbazel.find_build_file')

describe('libbazel.find_build_file', function()
    local tmpdir

    before_each(function()
        tmpdir = Path:new(vim.fn.tempname())
        tmpdir:mkdir({ parents = true })
    end)

    after_each(function()
        tmpdir:rm({ recursive = true })
    end)

    it('finds BUILD.bazel in the same directory', function()
        Path:new(tmpdir, 'pkg'):mkdir()
        local build = Path:new(tmpdir, 'pkg', 'BUILD.bazel')
        build:touch()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute())
        assert.are.equal(build:absolute(), result)
    end)

    it('finds BUILD in the same directory', function()
        Path:new(tmpdir, 'pkg'):mkdir()
        local build = Path:new(tmpdir, 'pkg', 'BUILD')
        build:touch()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute())
        assert.are.equal(build:absolute(), result)
    end)

    it('prefers BUILD.bazel over BUILD', function()
        Path:new(tmpdir, 'pkg'):mkdir()
        local bazel = Path:new(tmpdir, 'pkg', 'BUILD.bazel')
        bazel:touch()
        Path:new(tmpdir, 'pkg', 'BUILD'):touch()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute())
        assert.are.equal(bazel:absolute(), result)
    end)

    it('walks up to parent directory', function()
        Path:new(tmpdir, 'pkg', 'sub'):mkdir({ parents = true })
        local build = Path:new(tmpdir, 'pkg', 'BUILD.bazel')
        build:touch()
        local src = Path:new(tmpdir, 'pkg', 'sub', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute())
        assert.are.equal(build:absolute(), result)
    end)

    it('stops at boundary', function()
        Path:new(tmpdir, 'pkg', 'sub'):mkdir({ parents = true })
        -- BUILD exists above pkg, but boundary is at pkg
        local build = Path:new(tmpdir, 'BUILD.bazel')
        build:touch()
        local src = Path:new(tmpdir, 'pkg', 'sub', 'foo.cc')
        src:touch()

        local boundary = Path:new(tmpdir, 'pkg'):absolute()
        local result = find_build_file(src:absolute(), boundary)
        assert.is_nil(result)
    end)

    it('stops at workspace boundary', function()
        Path:new(tmpdir, 'WORKSPACE'):touch()
        Path:new(tmpdir, 'pkg'):mkdir()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute(), 'workspace')
        assert.is_nil(result)
    end)

    it('stops at git boundary', function()
        Path:new(tmpdir, '.git'):mkdir()
        Path:new(tmpdir, 'pkg'):mkdir()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute(), 'git')
        assert.is_nil(result)
    end)

    it('returns nil when no BUILD file exists', function()
        Path:new(tmpdir, 'pkg'):mkdir()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        local result = find_build_file(src:absolute(), tmpdir:absolute())
        assert.is_nil(result)
    end)

    it('respects custom build_files list', function()
        Path:new(tmpdir, 'pkg'):mkdir()
        local build = Path:new(tmpdir, 'pkg', 'BUILD')
        build:touch()
        local src = Path:new(tmpdir, 'pkg', 'foo.cc')
        src:touch()

        -- Only look for BUILD.bazel, not BUILD
        local result = find_build_file(src:absolute(), nil, { 'BUILD.bazel' })
        assert.is_nil(result)
    end)
end)
