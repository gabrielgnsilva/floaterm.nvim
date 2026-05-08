local M = {}

---@class FloatermState
M.state = { floating = { buf = -1, win = -1 } }

M.create_window = require('floaterm.core.create_window')

return M
