# Advent of Code 2026

Solutions for [Advent of Code 2026](https://adventofcode.com/2026) in multiple languages.

## Setup

Run the one-time setup first: [AOC_FETCH_SETUP.md](./AOC_FETCH_SETUP.md)

## Supported Languages

- 🟣 C# (.NET 10)
- 🔷 Zig
- 🟢 Julia

## Creating a New Day

```bash
# Pick your language, e.g. C#
cd csharp

# Create day + fetch task and input from adventofcode.com
./create-day.sh 1 --fetch

# Create day + use pasted task content (no network required)
./create-day.sh 1 --task-file task.md

# Create day manually (edit task.md / input.txt yourself)
./create-day.sh 1
```

## Pulling the Task

- **From the site:** `./.aoc-fetch.sh <day> task` (or `task2`, `both`, `input`)
- **From pasted content:** `./.aoc-paste-task.sh <day> <language> [task-file]`

## Workflow

1. Create the day (with `--fetch` or `--task-file`)
2. Implement `Part1` / `Part2` and iterate on the example tests
3. After solving Part 1, fetch Part 2: `../.aoc-update-task.sh <day> <language>`
4. Solve Part 2

## Structure

```
2026/
├── .aoc-fetch.sh         # Fetch task/input from adventofcode.com
├── .aoc-paste-task.sh    # Save pasted task content -> task.md
├── .aoc-update-task.sh   # Fetch Part 2 task -> task.md
├── .aoc-parse-examples.sh
├── .aoc-generate-tests.sh
├── .gitignore
├── AOC_FETCH_SETUP.md
├── csharp/  zig/  julia/
│   ├── create-day.sh     # ./create-day.sh <day> [--fetch] [--task-file <path>]
│   └── template/         # day skeleton (input.txt, task.md, solution stubs)
└── day-N/                # Created per day (e.g. csharp/day-1)
```

## Progress

| Day | C# | Zig | Julia |
|-----|----|----|-------|
| 1   | ✅ | ⬜ | ⬜     |
| 2   | ✅ | ⬜ | ⬜     |
| 3   | ✅ | ⬜ | ⬜     |
| 4   | ✅ | ⬜ | ⬜     |
| 5   | 🟡 | ⬜ | ⬜     |

Legend: ⬜ Not started | 🟡 Part 1 | ✅ Complete

Happy coding! 🎄⭐
