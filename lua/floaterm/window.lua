local M = {}

local function centered_axis(total, ratio)
  local size = math.floor(total * ratio)
  local offset = math.floor((total - size) / 2)

  return size, offset
end

function M.editor_size()
  return {
    width = vim.o.columns,
    height = vim.o.lines - vim.o.cmdheight,
  }
end

function M.build_open_config(opts, editor)
  local width, col = centered_axis(editor.width, opts.size.width_ratio)
  local height = math.floor(editor.height * opts.size.height_ratio)
  local row = math.floor((editor.height - height) * opts.size.row_ratio)

  return {
    title = opts.title,
    title_pos = 'center',
    relative = 'editor',
    width = width,
    height = height,
    col = col,
    row = row,
    zindex = opts.zindex,
    border = opts.border,
    style = 'minimal',
  }
end

function M.build_resize_config(opts, editor)
  local width, col = centered_axis(editor.width, opts.size.resize_width_ratio)
  local height, row = centered_axis(editor.height, opts.size.resize_height_ratio)

  return {
    relative = 'editor',
    width = width,
    height = height,
    col = col,
    row = row,
  }
end

function M.open(opts, buf)
  local win = vim.api.nvim_open_win(buf, true, M.build_open_config(opts, M.editor_size()))
  return { buf = buf, win = win }
end

return M
