---@module 'auto-save'

return {
  'okuuva/auto-save.nvim',
  version = '*',
  event = { 'InsertLeave', 'TextChanged' }, -- optional for lazy loading on trigger events
  -- In a diff run, git's mergetool reads a saved MERGED as your resolution, so only :w writes it
  cond = not require('config.util').is_diff_run(vim.v.argv),
  opts = {
    -- see: https://github.com/okuuva/auto-save.nvim
    condition = function()
      local file_is_mine = vim.bo.filetype ~= '' and vim.bo.buftype == ''
      return file_is_mine
    end,
    debounce_delay = 10000, -- shorter delays make me race to avoid formatting happening while I'm still editing
    write_all_buffers = true,
  },
}
