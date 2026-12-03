-- Advent of Code keys and tasks for Neovim started in this directory.
-- Neovim reads this file because the dotfiles turn on 'exrc'. The first time, and after every
-- change, it asks whether to trust the file: read it, then answer "a" (allow).
--   :Aoc [day] [year]  make day: create that day (default: today) and open its solution.py
--   <leader>rm         pick run / day / submit; submit asks for the part and the answer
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

-- overseer's recipe for directory-local tasks (doc/recipes.md): the condition keeps these tasks
-- to this directory even after a :cd elsewhere. One template per make target, tagged 'aoc', so
-- <leader>rm shows them in a picker. overseer opens its form only for a required param that has no
-- value: run/day therefore start at once (D and Y default to the current file's day and year),
-- submit asks for the part and the answer.
local function day_params(extra)
  local day = vim.api.nvim_buf_get_name(0):match('/day(%d+)/')
  local year = vim.api.nvim_buf_get_name(0):match('/(%d%d%d%d)/day%d+/')
  local params = {
    D = { type = 'integer', desc = 'day', default = tonumber(day) or tonumber(os.date('%d')), order = 1 },
    Y = { type = 'integer', desc = 'year', default = tonumber(year) or tonumber(os.date('%Y')), order = 2 },
  }
  return vim.tbl_extend('force', params, extra or {})
end

local function make_template(target, desc, extra_params)
  overseer.register_template({
    name = 'aoc ' .. target,
    desc = desc,
    tags = { 'aoc' },
    condition = { dir = root },
    params = function() return day_params(extra_params) end,
    builder = function(p)
      local cmd = { 'make', target, 'D=' .. p.D, 'Y=' .. p.Y }
      if p.P then table.insert(cmd, 'P=' .. p.P) end
      if p.A then table.insert(cmd, 'A=' .. p.A) end
      return { name = table.concat(cmd, ' '), cmd = cmd, cwd = root }
    end,
  })
end

make_template('run', 'run the examples, then your input')
make_template('day', 'create the day and fetch its input')
make_template('submit', 'send an answer to adventofcode.com', {
  P = { type = 'enum', desc = 'part: type a (part 1) or b (part 2)', choices = { 'a', 'b' }, order = 3 },
  A = { type = 'string', desc = 'your answer', order = 4 },
})

local map = function(lhs, rhs, desc) vim.keymap.set('n', lhs, rhs, { desc = desc }) end
map('<leader>rm', function() overseer.run_task({ tags = { 'aoc' }, first = false }) end, 'Advent of Code: run / day / submit')
map('<leader>ri', function()
  vim.cmd.vsplit(vim.fn.fnameescape(vim.fs.joinpath(vim.fn.expand('%:p:h'), 'input.txt')))
end, 'Advent of Code: open input.txt')

vim.api.nvim_create_user_command('Aoc', function(opts)
  local day = tonumber(opts.fargs[1]) or tonumber(os.date('%d'))
  local year = tonumber(opts.fargs[2]) or tonumber(os.date('%Y'))
  overseer.run_task({ name = 'aoc day', params = { D = day, Y = year } }, function(task)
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
