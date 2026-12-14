-- Tests for is_diff_run in lua/config/util/init.lua.
--
-- Run with: nvim --clean --headless -l tests/diff_run_test.lua
--
-- git's difftool and mergetool start Neovim with -d, and session restore, auto-save and
-- format-on-save stand down in such a run. vim.v.argv is read-only, so these tests pass argv in.

local repo = vim.fn.fnamemodify(debug.getinfo(1, 'S').source:sub(2), ':p:h:h')
package.path = repo .. '/lua/?.lua;' .. repo .. '/lua/?/init.lua;' .. package.path

local util = require('config.util')

local failures = 0
local function test(name, fn)
  local ok, err = pcall(fn)
  if ok then
    io.write('ok    ' .. name .. '\n')
  else
    failures = failures + 1
    io.write('FAIL  ' .. name .. '\n      ' .. tostring(err) .. '\n')
  end
end

test(
  'a Neovim git difftool starts is a diff run',
  function() assert(util.is_diff_run({ 'nvim', '-d', '--', 'local', 'remote' }) == true) end
)

test('a Neovim git mergetool starts is a diff run', function()
  local argv = { 'nvim', '-d', '-c', 'wincmd J', '--', 'merged', 'local', 'base', 'remote' }
  assert(util.is_diff_run(argv) == true)
end)

test('a Neovim opened on a file is not a diff run', function() assert(util.is_diff_run({ 'nvim', 'notes.txt' }) == false) end)

test('a Neovim opened with no arguments is not a diff run', function() assert(util.is_diff_run({ 'nvim' }) == false) end)

if failures > 0 then
  io.write(failures .. ' failed\n')
  os.exit(1)
end
io.write('all passed\n')
