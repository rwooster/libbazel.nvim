# libbazel.nvim

Lua utilities for working with Bazel projects in Neovim. Provides workspace detection, BUILD file discovery, and treesitter-based BUILD file parsing.

## Requirements

- Neovim 0.9+
- [plenary.nvim](https://github.com/nvim-lua/plenary.nvim)
- [nvim-treesitter](https://github.com/nvim-treesitter/nvim-treesitter) with the `python` parser installed (Starlark is parsed as Python)

## Installation

With [lazy.nvim](https://github.com/folke/lazy.nvim):

```lua
{ 'rwooster/libbazel.nvim', dependencies = { 'nvim-lua/plenary.nvim', 'nvim-treesitter/nvim-treesitter' } }
```

## Modules

| Module | Description |
|--------|-------------|
| `libbazel.workspace` | Find Bazel workspace root (`WORKSPACE`, `MODULE.bazel`) or git root |
| `libbazel.find_build_file` | Walk up directories to find the nearest BUILD file |
| `libbazel.parse` | Treesitter-based parsing of BUILD file rules |
