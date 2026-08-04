local M = {}

local default_config = {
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
}

local ratio_paths = {
  'size.width_ratio',
  'size.height_ratio',
  'size.row_ratio',
  'size.resize_width_ratio',
  'size.resize_height_ratio',
}

local function clone_defaults()
  return vim.deepcopy(default_config)
end

local function read_path(tbl, path)
  local value = tbl

  for key in path:gmatch('[^.]+') do
    value = value[key]
  end

  return value
end

local function validate(config)
  if type(config.keys.toggle) ~= 'string' or config.keys.toggle == '' then
    error('floaterm: keys.toggle must be a non-empty string')
  end

  if type(config.keys.escape) ~= 'string' or config.keys.escape == '' then
    error('floaterm: keys.escape must be a non-empty string')
  end

  if type(config.use_oil_cwd) ~= 'boolean' then
    error('floaterm: use_oil_cwd must be a boolean')
  end

  for _, path in ipairs(ratio_paths) do
    local value = read_path(config, path)
    if type(value) ~= 'number' or value <= 0 or value > 1 then
      error(string.format('floaterm: %s must be between 0 and 1', path))
    end
  end

  return config
end

function M.defaults()
  return clone_defaults()
end

function M.merge(opts)
  local merged = vim.tbl_deep_extend('force', clone_defaults(), opts or {})
  return validate(merged)
end

return M
