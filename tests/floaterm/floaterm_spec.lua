describe('floaterm', function()
  local original_keymap_set
  local original_create_augroup
  local original_create_autocmd
  local original_win_is_valid
  local original_open_win
  local original_create_buf
  local original_buf_is_valid
  local original_feedkeys
  local original_terminal
  local original_termopen
  local original_win_hide
  local original_win_set_config
  local original_buf_get_option
  local original_oil

  before_each(function()
    package.loaded['floaterm'] = nil

    original_keymap_set = vim.keymap.set
    original_create_augroup = vim.api.nvim_create_augroup
    original_create_autocmd = vim.api.nvim_create_autocmd
    original_win_is_valid = vim.api.nvim_win_is_valid
    original_open_win = vim.api.nvim_open_win
    original_create_buf = vim.api.nvim_create_buf
    original_buf_is_valid = vim.api.nvim_buf_is_valid
    original_feedkeys = vim.api.nvim_feedkeys
    original_terminal = vim.cmd.terminal
    original_termopen = vim.fn.termopen
    original_win_hide = vim.api.nvim_win_hide
    original_win_set_config = vim.api.nvim_win_set_config
    original_buf_get_option = vim.api.nvim_buf_get_option
    original_oil = package.loaded.oil
  end)

  after_each(function()
    vim.keymap.set = original_keymap_set
    vim.api.nvim_create_augroup = original_create_augroup
    vim.api.nvim_create_autocmd = original_create_autocmd
    vim.api.nvim_win_is_valid = original_win_is_valid
    vim.api.nvim_open_win = original_open_win
    vim.api.nvim_create_buf = original_create_buf
    vim.api.nvim_buf_is_valid = original_buf_is_valid
    vim.api.nvim_feedkeys = original_feedkeys
    vim.cmd.terminal = original_terminal
    vim.fn.termopen = original_termopen
    vim.api.nvim_win_hide = original_win_hide
    vim.api.nvim_win_set_config = original_win_set_config
    vim.api.nvim_buf_get_option = original_buf_get_option
    package.loaded.oil = original_oil
  end)

  it('merges user options on setup', function()
    local plugin = require('floaterm')
    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end

    plugin.setup({
      keys = {
        toggle = '<leader>ft',
      },
      title = 'My Terminal',
      size = {
        width_ratio = 0.7,
      },
    })

    assert.are.equal('<leader>ft', plugin.config.keys.toggle)
    assert.are.equal('My Terminal', plugin.config.title)
    assert.are.equal(0.7, plugin.config.size.width_ratio)
    assert.are.equal(0.8, plugin.config.size.height_ratio)
  end)

  it('registers configured keymaps on setup', function()
    local plugin = require('floaterm')
    local calls = {}

    vim.keymap.set = function(mode, lhs, rhs, opts)
      table.insert(calls, { mode = mode, lhs = lhs, rhs = rhs, opts = opts })
    end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end

    plugin.setup({
      keys = {
        toggle = '<leader>ft',
        escape = '<C-q>',
      },
    })

    assert.are.equal(2, #calls)
    assert.are.equal('n', calls[1].mode)
    assert.are.equal('<leader>ft', calls[1].lhs)
    assert.are.equal(plugin.toggle, calls[1].rhs)
    assert.are.equal('t', calls[2].mode)
    assert.are.equal('<C-q>', calls[2].lhs)
  end)

  it('returns terminal escape sequence', function()
    local plugin = require('floaterm')
    assert.are.equal('<C-\\><C-n>', plugin.exit_terminal_mode())
  end)

  it('opens terminal window when toggled closed -> open', function()
    local plugin = require('floaterm')
    local terminal_called = false
    local feedkeys_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.api.nvim_feedkeys = function()
      feedkeys_called = true
    end

    plugin.setup({ enter_insert = true })
    plugin.toggle()

    assert.is_true(terminal_called)
    assert.is_true(feedkeys_called)
  end)

  it('does not enter insert mode when disabled', function()
    local plugin = require('floaterm')
    local feedkeys_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function() end
    vim.api.nvim_feedkeys = function()
      feedkeys_called = true
    end

    plugin.setup({ enter_insert = false })
    plugin.toggle()

    assert.is_false(feedkeys_called)
  end)

  it('hides terminal window when toggled open -> closed', function()
    local plugin = require('floaterm')
    local hidden = false
    local win_checks = 0
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function() end
    vim.api.nvim_feedkeys = function() end
    vim.api.nvim_win_hide = function()
      hidden = true
    end
    vim.api.nvim_win_is_valid = function()
      win_checks = win_checks + 1
      return win_checks > 1
    end

    plugin.setup({})
    plugin.toggle()
    plugin.toggle()

    assert.is_true(hidden)
  end)

  it('reuses an existing terminal buffer without opening a new terminal job', function()
    local plugin = require('floaterm')
    local terminal_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.api.nvim_buf_get_option = function(_, name)
      if name == 'buftype' then
        return 'terminal'
      end
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.api.nvim_feedkeys = function() end

    plugin.setup({})
    plugin.toggle()

    assert.is_false(terminal_called)
  end)

  it('opens terminal using oil current directory when enabled', function()
    local plugin = require('floaterm')
    local termopen_opts
    local terminal_called = false
    local real_buf = original_create_buf(false, true)
    local oil_buf = original_create_buf(false, true)
    local current_buf = oil_buf

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      current_buf = real_buf
      return 20
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.fn.termopen = function(_, opts)
      termopen_opts = opts
    end
    vim.api.nvim_feedkeys = function() end
    package.loaded.oil = {
      get_current_dir = function()
        if current_buf == oil_buf then
          return '/tmp/project'
        end

        return nil
      end,
    }

    plugin.setup({ use_oil_cwd = true })
    plugin.toggle()

    assert.is_false(terminal_called)
    assert.are.same({ cwd = '/tmp/project' }, termopen_opts)
  end)

  it('falls back to default terminal cwd when oil cwd is disabled', function()
    local plugin = require('floaterm')
    local termopen_called = false
    local terminal_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.fn.termopen = function()
      termopen_called = true
    end
    vim.api.nvim_feedkeys = function() end
    package.loaded.oil = {
      get_current_dir = function()
        return '/tmp/project'
      end,
    }

    plugin.setup({ use_oil_cwd = false })
    plugin.toggle()

    assert.is_true(terminal_called)
    assert.is_false(termopen_called)
  end)

  it('uses oil current directory when enabled for a single toggle', function()
    local plugin = require('floaterm')
    local termopen_opts
    local terminal_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.fn.termopen = function(_, opts)
      termopen_opts = opts
    end
    vim.api.nvim_feedkeys = function() end
    package.loaded.oil = {
      get_current_dir = function()
        return '/tmp/project'
      end,
    }

    plugin.setup({ use_oil_cwd = false })
    plugin.toggle({ use_oil_cwd = true })

    assert.is_false(terminal_called)
    assert.are.same({ cwd = '/tmp/project' }, termopen_opts)
    assert.is_false(plugin.config.use_oil_cwd)
  end)

  it('falls back to default terminal cwd when oil cwd lookup fails', function()
    local plugin = require('floaterm')
    local termopen_called = false
    local terminal_called = false
    local real_buf = original_create_buf(false, true)

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function() end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_buf_is_valid = function()
      return false
    end
    vim.api.nvim_create_buf = function()
      return real_buf
    end
    vim.api.nvim_open_win = function()
      return 20
    end
    vim.cmd.terminal = function()
      terminal_called = true
    end
    vim.fn.termopen = function()
      termopen_called = true
    end
    vim.api.nvim_feedkeys = function() end
    package.loaded.oil = {
      get_current_dir = function()
        error('not an oil buffer')
      end,
    }

    plugin.setup({ use_oil_cwd = true })
    plugin.toggle()

    assert.is_true(terminal_called)
    assert.is_false(termopen_called)
  end)

  it('resizes the floating window on VimResized when open', function()
    local plugin = require('floaterm')
    local resize_callback
    local resize_config

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function(_, opts)
      resize_callback = opts.callback
    end
    vim.api.nvim_win_is_valid = function(win)
      return win == 20
    end
    vim.api.nvim_win_set_config = function(_, config)
      resize_config = config
    end

    plugin.setup({
      size = {
        resize_width_ratio = 0.6,
        resize_height_ratio = 0.5,
      },
    })

    require('floaterm.core').state.floating.win = 20
    resize_callback()

    assert.are.same({
      relative = 'editor',
      width = math.floor(vim.o.columns * 0.6),
      height = math.floor((vim.o.lines - vim.o.cmdheight) * 0.5),
      col = math.floor((vim.o.columns - math.floor(vim.o.columns * 0.6)) / 2),
      row = math.floor(((vim.o.lines - vim.o.cmdheight) - math.floor((vim.o.lines - vim.o.cmdheight) * 0.5)) / 2),
    }, resize_config)
  end)

  it('does not resize when the floating window is invalid', function()
    local plugin = require('floaterm')
    local resize_callback
    local resize_called = false

    vim.keymap.set = function() end
    vim.api.nvim_create_augroup = function()
      return 1
    end
    vim.api.nvim_create_autocmd = function(_, opts)
      resize_callback = opts.callback
    end
    vim.api.nvim_win_is_valid = function()
      return false
    end
    vim.api.nvim_win_set_config = function()
      resize_called = true
    end

    plugin.setup({})
    resize_callback()

    assert.is_false(resize_called)
  end)
end)
