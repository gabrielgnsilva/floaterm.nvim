local core = require('floaterm.core')
local floaterm_config = require('floaterm.config')
local window = require('floaterm.window')

---@class Floaterm
local M = {}

---@type FloatermConfig
M.config = floaterm_config.defaults()

local function register_keymaps(config)
  vim.keymap.set('n', config.keys.toggle, M.toggle, {
    desc = 'Open floating terminal',
  })
  vim.keymap.set('t', config.keys.escape, M.exit_terminal_mode, {
    desc = 'Exit terminal mode',
    expr = true,
  })
end

local function resize_window_if_open(config)
  if not vim.api.nvim_win_is_valid(core.state.floating.win) then
    return
  end

  vim.api.nvim_win_set_config(
    core.state.floating.win,
    window.build_resize_config(config, window.editor_size())
  )
end

local function ensure_terminal_buffer()
  if vim.api.nvim_buf_get_option(core.state.floating.buf, 'buftype') == 'terminal' then
    return
  end

  vim.cmd.terminal()
end

local function enter_insert_mode_if_needed(config)
  if not config.enter_insert then
    return
  end

  vim.api.nvim_feedkeys('A', 'n', false)
end

function M.setup(opts)
  if M._initialized then
    return
  end

  M._initialized = true

  M.config = floaterm_config.merge(opts)

  register_keymaps(M.config)
  vim.api.nvim_create_autocmd('VimResized', {
    group = vim.api.nvim_create_augroup('FloatingTerminal', { clear = true }),
    callback = function()
      resize_window_if_open(M.config)
    end,
  })
end

function M.exit_terminal_mode()
  return '<C-\\><C-n>'
end

function M.toggle()
  if not vim.api.nvim_win_is_valid(core.state.floating.win) then
    core.state.floating = core.create_window(M.config, core.state.floating.buf)
    ensure_terminal_buffer()
    enter_insert_mode_if_needed(M.config)
    return
  end

  vim.api.nvim_win_hide(core.state.floating.win)
end

return M
