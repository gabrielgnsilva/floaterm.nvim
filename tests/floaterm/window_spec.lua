describe('floaterm window', function()
  before_each(function()
    package.loaded['floaterm.window'] = nil
  end)

  it('builds centered open window config from editor size', function()
    local window = require('floaterm.window')

    local config = window.build_open_config({
      title = 'Floating Terminal',
      border = 'rounded',
      zindex = 50,
      size = {
        width_ratio = 0.8,
        height_ratio = 0.8,
        row_ratio = 1 / 3,
      },
    }, {
      width = 200,
      height = 90,
    })

    assert.are.same({
      title = 'Floating Terminal',
      title_pos = 'center',
      relative = 'editor',
      width = 160,
      height = 72,
      col = 20,
      row = 6,
      zindex = 50,
      border = 'rounded',
      style = 'minimal',
    }, config)
  end)

  it('builds resize config using resize ratios', function()
    local window = require('floaterm.window')

    local config = window.build_resize_config({
      size = {
        resize_width_ratio = 0.9,
        resize_height_ratio = 0.75,
      },
    }, {
      width = 200,
      height = 90,
    })

    assert.are.same({
      relative = 'editor',
      width = 180,
      height = 67,
      col = 10,
      row = 11,
    }, config)
  end)
end)
