-- Advent of Code keys and tasks for Neovim started in this directory.
-- Neovim reads this file because the dotfiles turn on 'exrc'. The first time, and after every
-- change, it asks whether to trust the file: read it, then answer "a" (allow).
--   :Aoc [day] [year]  make day: create that day (default: today) and open its solution.py
--   <leader>rm         a make target here: run / day / submit (asks for D, Y, P, A)
--   <leader>ri         open input.txt next to the current file
-- The general run keys (<leader>rr, <leader>ro, <leader>rl) come from the dotfiles.
-- Docs: https://docs.matvs.dev/aoc-lib/guides/neovim/
local ok, overseer = pcall(require, 'overseer')
if not ok then
  vim.notify('advent-of-code/.nvim.lua needs overseer.nvim', vim.log.levels.WARN)
  return
end

-- 'exrc' reads this file from the directory Neovim starts in, so that is this repository.
local root = vim.fn.getcwd()

-- overseer's recipe for directory-local tasks (doc/recipes.md): the condition keeps this task
-- to this directory even after a :cd elsewhere.
overseer.register_template({
  name = 'aoc make',
  condition = { dir = root },
  params = function()
    local day = vim.api.nvim_buf_get_name(0):match('/day(%d+)/')
    return {
      -- No default on purpose: overseer opens the form only when a required param has no
      -- value, so this one empty field is what makes <leader>rm ask (D and Y come prefilled).
      target = { type = 'enum', choices = { 'run', 'day', 'submit' }, order = 1 },
      D = { type = 'integer', desc = 'day', default = tonumber(day) or tonumber(os.date('%d')), order = 2 },
      Y = { type = 'integer', desc = 'year', default = tonumber(os.date('%Y')), order = 3 },
      P = { type = 'enum', desc = 'part (submit)', choices = { 'a', 'b' }, optional = true, order = 4 },
      A = { type = 'string', desc = 'answer (submit)', optional = true, order = 5 },
    }
  end,
  builder = function(p)
    local cmd = { 'make', p.target, 'D=' .. p.D, 'Y=' .. p.Y }
    if p.P then table.insert(cmd, 'P=' .. p.P) end
    if p.A then table.insert(cmd, 'A=' .. p.A) end
    return { name = table.concat(cmd, ' '), cmd = cmd, cwd = root }
  end,
})

local map = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end
map('<leader>rm', function() overseer.run_task({ name = 'aoc make' }) end, 'Advent of Code: make target')
map('<leader>ri', function()
  vim.cmd.vsplit(vim.fn.fnameescape(vim.fs.joinpath(vim.fn.expand('%:p:h'), 'input.txt')))
end, 'Advent of Code: open input.txt')

vim.api.nvim_create_user_command('Aoc', function(opts)
  local day = tonumber(opts.fargs[1]) or tonumber(os.date('%d'))
  local year = tonumber(opts.fargs[2]) or tonumber(os.date('%Y'))
  overseer.run_task({ name = 'aoc make', params = { target = 'day', D = day, Y = year } }, function(task)
    if not task then return end
    task:subscribe('on_complete', function(_, status)
      if status ~= 'SUCCESS' then
        task:open_output('horizontal')
        return true
      end
      vim.schedule(function()
        vim.cmd.edit(vim.fn.fnameescape(string.format('%s/%d/day%02d/solution.py', root, year, day)))
      end)
      return true -- unsubscribe
    end)
  end)
end, { nargs = '*', desc = 'Advent of Code: create a day and open it' })
