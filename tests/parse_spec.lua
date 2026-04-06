local parse = require('libbazel.parse')

describe('libbazel.parse', function()
    local bufnr

    before_each(function()
        bufnr = vim.api.nvim_create_buf(true, false)
    end)

    after_each(function()
        vim.api.nvim_buf_delete(bufnr, { force = true })
    end)

    local function set_build_content(lines)
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
        vim.bo[bufnr].filetype = 'python'
    end

    describe('find_rule_line', function()
        it('finds rule by filename in srcs', function()
            set_build_content({
                'cc_library(',
                '    name = "foo",',
                '    srcs = ["foo.cc"],',
                ')',
            })

            local row = parse.find_rule_line(bufnr, 'foo.cc')
            assert.are.equal(0, row)
        end)

        it('finds rule by filename in hdrs', function()
            set_build_content({
                'cc_library(',
                '    name = "foo",',
                '    hdrs = ["foo.h"],',
                ')',
            })

            local row = parse.find_rule_line(bufnr, 'foo.h')
            assert.are.equal(0, row)
        end)

        it('falls back to name matching by stem', function()
            set_build_content({
                'cc_library(',
                '    name = "foo",',
                '    srcs = ["bar.cc"],',
                ')',
            })

            local row = parse.find_rule_line(bufnr, 'foo.cc')
            assert.are.equal(0, row)
        end)

        it('finds the correct rule among multiple', function()
            set_build_content({
                'cc_library(',
                '    name = "alpha",',
                '    srcs = ["alpha.cc"],',
                ')',
                '',
                'cc_library(',
                '    name = "beta",',
                '    srcs = ["beta.cc"],',
                ')',
            })

            local row = parse.find_rule_line(bufnr, 'beta.cc')
            assert.are.equal(5, row)
        end)

        it('returns nil when no rule matches', function()
            set_build_content({
                'cc_library(',
                '    name = "foo",',
                '    srcs = ["foo.cc"],',
                ')',
            })

            local row = parse.find_rule_line(bufnr, 'nonexistent.cc')
            assert.is_nil(row)
        end)

        it('returns nil for empty buffer', function()
            set_build_content({})

            local row = parse.find_rule_line(bufnr, 'foo.cc')
            assert.is_nil(row)
        end)
    end)

    describe('iter_rules', function()
        it('iterates over top-level rules', function()
            set_build_content({
                'cc_library(',
                '    name = "a",',
                ')',
                '',
                'cc_test(',
                '    name = "b",',
                ')',
            })

            local count = 0
            for _ in parse.iter_rules(bufnr) do
                count = count + 1
            end
            assert.are.equal(2, count)
        end)

        it('skips non-call expressions', function()
            set_build_content({
                'load("//tools:defs.bzl", "my_rule")',
                '',
                'X = 42',
                '',
                'cc_library(',
                '    name = "a",',
                ')',
            })

            local count = 0
            for _ in parse.iter_rules(bufnr) do
                count = count + 1
            end
            -- load() is a call, cc_library() is a call, X = 42 is not
            assert.are.equal(2, count)
        end)
    end)
end)
