local window = require('floaterm.window')

local function create_window(opts, buf)
  if not vim.api.nvim_buf_is_valid(buf) then
    buf = vim.api.nvim_create_buf(false, true)
  end

  return window.open(opts or {}, buf)
end

return create_window
