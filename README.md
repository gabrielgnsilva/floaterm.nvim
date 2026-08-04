<!-- @format -->

# floaterm.nvim

Simple Neovim plugin to toggle a floating terminal window.

## Features

- Provides a `:FloatingTerminal` command
- Optional keymap for toggling the terminal
- Configurable exit key in terminal mode
- Configurable floating window size and layout
- Automatically resizes the floating window on `VimResized`
- Optionally starts the terminal in the current `oil.nvim` directory

## Plugin structure

- `plugin/floaterm.lua` registers the `:FloatingTerminal` command
- `lua/floaterm.lua` exposes `setup(opts)`, `toggle()`, and `exit_terminal_mode()`
- `lua/floaterm/config.lua` owns defaults, merging, and config validation
- `lua/floaterm/window.lua` owns floating window layout calculations

## Requirements

- Neovim 0.10+

## Installation

### lazy.nvim

```lua
{
  'gabrielgnsilva/floaterm.nvim',
  cmd = 'FloatingTerminal',
  keys = '<leader>t',
  opts = {},
}
```

## Default configuration

```lua
require('floaterm').setup({
  keys = {
    toggle = '<leader>t',
    escape = '<Esc><Esc>',
  },
  title = 'Floating Terminal',
  border = 'rounded',
  zindex = 50,
  enter_insert = true,
  use_oil_cwd = false,
  size = {
    width_ratio = 0.8,
    height_ratio = 0.8,
    row_ratio = 1 / 3,
    resize_width_ratio = 0.9,
    resize_height_ratio = 0.9,
  },
})
```

## Usage

### Command

- `:FloatingTerminal`

Toggles the floating terminal window.

### Keymaps

By default:

- Normal mode: `<leader>t`
- Terminal mode: `<Esc><Esc>`

## Configuration examples

### Change the toggle keymap

```lua
require('floaterm').setup({
  keys = {
    toggle = '<leader>ft',
  },
})
```

### Change the terminal exit keymap

```lua
require('floaterm').setup({
  keys = {
    escape = '<C-q>',
  },
})
```

### Open without entering insert mode

```lua
require('floaterm').setup({
  enter_insert = false,
})
```

### Use the current oil.nvim directory

When enabled, opening the terminal from an `oil.nvim` buffer starts the terminal in
that directory. If `oil.nvim` is unavailable or no Oil directory is active, the
terminal uses Neovim's current working directory.

```lua
require('floaterm').setup({
  use_oil_cwd = true,
})
```

Or keep it disabled by default and use Oil's directory only in one keymap:

```lua
require('floaterm').setup({
  use_oil_cwd = false,
})

vim.keymap.set('n', '<leader>ot', function()
  require('floaterm').toggle({ use_oil_cwd = true })
end, { desc = 'Open terminal in oil.nvim directory' })
```

### Customize size ratios

```lua
require('floaterm').setup({
  size = {
    width_ratio = 0.7,
    height_ratio = 0.7,
    row_ratio = 0.2,
    resize_width_ratio = 0.85,
    resize_height_ratio = 0.85,
  },
})
```

## Notes

- The plugin uses a scratch buffer and opens a terminal in it when needed.
- The terminal buffer is reused between toggles when possible.
- Setup validates keymaps and size ratios early, so invalid configs fail fast.

## Testing

From the plugin directory:

```bash
make test
```

## Release process

See [RELEASE.md](./RELEASE.md) for the release checklist and version tag strategy.
