-- Bootstrap lazy.nvim into tests/.deps
local root = vim.fn.fnamemodify('tests/.deps', ':p')
local lazypath = root .. '/lazy.nvim'
if not (vim.uv or vim.loop).fs_stat(lazypath) then
    vim.fn.system({ 'git', 'clone', '--filter=blob:none', '--branch=stable',
        'https://github.com/folke/lazy.nvim.git', lazypath })
end
vim.opt.rtp:prepend(lazypath)

require('lazy').setup({
    { 'nvim-lua/plenary.nvim', lazy = false },
    { 'nvim-treesitter/nvim-treesitter', branch = 'main' },
    {
        'mason-org/mason.nvim',
        opts = { install_root_dir = root .. '/mason' },
    },
    {
        'WhoIsSethDaniel/mason-tool-installer.nvim',
        opts = { ensure_installed = { 'tree-sitter-cli' } },
    },
}, {
    root = root,
    lockfile = root .. '/lazy-lock.json',
    checker = { enabled = false },
})

-- Block until mason-tool-installer finishes
require('mason-tool-installer').check_install(false)

-- Ensure the python parser is installed (needed to parse Starlark/BUILD files)
local ok = pcall(vim.treesitter.language.inspect, 'python')
if not ok then
    require('nvim-treesitter.install').install('python'):wait()
end

vim.opt.rtp:prepend('.')
