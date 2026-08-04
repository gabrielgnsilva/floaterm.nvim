describe('floaterm config', function()
  before_each(function()
    package.loaded['floaterm.config'] = nil
  end)

  it('returns a fresh merged config without mutating defaults', function()
    local config = require('floaterm.config')

    local merged = config.merge({
      title = 'Custom Terminal',
      size = {
        width_ratio = 0.7,
      },
    })

    local defaults = config.defaults()

    assert.are.equal('Custom Terminal', merged.title)
    assert.are.equal(0.7, merged.size.width_ratio)
    assert.are.equal('Floating Terminal', defaults.title)
    assert.are.equal(0.8, defaults.size.width_ratio)
  end)

  it('rejects invalid size ratios with useful errors', function()
    local config = require('floaterm.config')

    assert.has_error(function()
      config.merge({
        size = {
          width_ratio = 1.2,
        },
      })
    end, 'floaterm: size.width_ratio must be between 0 and 1')
  end)

  it('rejects non-string keymaps', function()
    local config = require('floaterm.config')

    assert.has_error(function()
      config.merge({
        keys = {
          toggle = 42,
        },
      })
    end, 'floaterm: keys.toggle must be a non-empty string')
  end)

  it('rejects invalid escape keymaps', function()
    local config = require('floaterm.config')

    assert.has_error(function()
      config.merge({
        keys = {
          escape = '',
        },
      })
    end, 'floaterm: keys.escape must be a non-empty string')
  end)

  it('rejects invalid oil cwd config', function()
    local config = require('floaterm.config')

    assert.has_error(function()
      config.merge({
        use_oil_cwd = 'yes',
      })
    end, 'floaterm: use_oil_cwd must be a boolean')
  end)

  it('rejects invalid size fields consistently', function()
    local config = require('floaterm.config')

    assert.has_error(function()
      config.merge({
        size = {
          height_ratio = 0,
        },
      })
    end, 'floaterm: size.height_ratio must be between 0 and 1')

    assert.has_error(function()
      config.merge({
        size = {
          row_ratio = 1.5,
        },
      })
    end, 'floaterm: size.row_ratio must be between 0 and 1')

    assert.has_error(function()
      config.merge({
        size = {
          resize_width_ratio = -0.1,
        },
      })
    end, 'floaterm: size.resize_width_ratio must be between 0 and 1')

    assert.has_error(function()
      config.merge({
        size = {
          resize_height_ratio = 2,
        },
      })
    end, 'floaterm: size.resize_height_ratio must be between 0 and 1')
  end)
end)
