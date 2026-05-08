if vim.g.loaded_floaterm_plugin == 1 then
  return
end
vim.g.loaded_floaterm_plugin = 1

vim.api.nvim_create_user_command('FloatingTerminal', function()
  require('floaterm').toggle()
end, { desc = 'Open floating terminal' })
