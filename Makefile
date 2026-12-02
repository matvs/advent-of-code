# Advent of Code, Python. Run from this directory. D = day, Y = year (default 2026).
#   make day D=3              create 2026/day03/solution.py, fetch the input
#   make run D=3              run it (examples first, then your input)
#   make input D=3            (re)fetch the input
#   make submit D=3 P=a A=42  submit 42 as part a (b = part 2)
Y ?= 2026
DD = $(shell printf %02d $(D))
LIB = ../../labs/aoc-lib

.PHONY: setup day run input submit check-d
setup:
	uv sync

check-d:
	@test -n "$(D)" || { echo "give a day: make $(MAKECMDGOALS) D=3"; exit 1; }

day: check-d setup
	AOC_ROOT=$(CURDIR) uv run $(LIB)/scaffold.sh $(Y) $(D) python

run: check-d
	cd $(Y)/day$(DD) && uv run python solution.py

input: check-d
	uv run aocd $(D) $(Y) > $(Y)/day$(DD)/input.txt
	@wc -l $(Y)/day$(DD)/input.txt

submit: check-d
	@test -n "$(P)" -a -n "$(A)" || { echo "make submit D=3 P=a A=42"; exit 1; }
	uv run python -c "from aocd import submit; submit('$(A)', part='$(P)', day=$(D), year=$(Y))"
