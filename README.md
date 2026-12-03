# advent-of-code

Solutions by year. 2015/2020 are C++, 2022 Haskell, 2023 Python (old style).
From 2026 on: Python on [aoc-lib](https://git.matvs.dev/matvs/aoc-lib)
(`labs/aoc-lib`, installed editable through `pyproject.toml`), one directory per day.

## Once

1. `cd /home/matvs/projects/apps/advent-of-code && make setup` – creates `.venv`.
2. Your AoC session cookie (browser dev tools → Cookies → adventofcode.com → `session`)
   goes into `~/.config/aocd/token`. Without it the input is left empty.

## Every day

```
make day D=3      # 2026/day03/solution.py + input.txt
make run D=3
make submit D=3 P=a A=<answer>
```

In Neovim: `:Aoc 3` does `make day` and opens the file, `Space r r` runs the
current file, `Space r i` opens its input.txt, `Space r m` runs a make target (submit
asks for the part and answer), `Space r o` lists every run.

## How a day file works

`solution.py` subclasses `aoc.Solution`: `parse` once, then `part1` / `part2`.
Paste the puzzle's example into `EXAMPLES` with the expected answers – the run
checks them first and refuses the real input while one fails. Library documentation:
[docs.matvs.dev/aoc-lib](https://docs.matvs.dev/aoc-lib/) (sources in `labs/aoc-lib/docs/`).

Inputs from 2024 on are git-ignored (the AoC author asks they not be republished).
