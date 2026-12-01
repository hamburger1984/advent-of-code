#!/bin/bash

FETCH_SCRIPT="../.aoc-fetch.sh"
CACHE_DIR="${HOME}/.aoc-cache/2026"

if [ -z "$1" ]; then
    echo "Usage: ./create-day.sh <day-number> [--fetch] [--task-file <path>]"
    echo "Example: ./create-day.sh 1"
    echo "Example: ./create-day.sh 1 --fetch  # Auto-fetch input and task"
    echo "Example: ./create-day.sh 1 --task-file task.md  # Use pasted task content"
    exit 1
fi

DAY=$1
FETCH_DATA=${2:-""}
TASK_FILE=${3:-""}
DAY_DIR="day-${DAY}"

if [ -d "$DAY_DIR" ]; then
    echo "Error: $DAY_DIR already exists"
    exit 1
fi

echo "Creating $DAY_DIR..."
cp -r template "$DAY_DIR"

if [ -n "$TASK_FILE" ]; then
    if [ ! -f "$TASK_FILE" ]; then
        echo "Error: Task file not found: $TASK_FILE"
        exit 1
    fi
    cp "$TASK_FILE" "$DAY_DIR/task.txt"
    echo "✓ Task copied from pasted content: $TASK_FILE"
elif [ "$FETCH_DATA" = "--fetch" ]; then
    INPUT_CACHE="${CACHE_DIR}/day${DAY}_input.txt"
    TASK_CACHE="${CACHE_DIR}/day${DAY}_task_part1.html"

    if [ -f "$INPUT_CACHE" ]; then
        echo "✓ Using cached input (shared across all languages)"
        cat "$INPUT_CACHE" > "$DAY_DIR/input.txt"
    elif [ -f "$FETCH_SCRIPT" ]; then
        echo "Fetching input from Advent of Code..."
        if INPUT=$("$FETCH_SCRIPT" "$DAY" input 2>/dev/null); then
            echo "$INPUT" > "$DAY_DIR/input.txt"
            echo "✓ Input saved to $DAY_DIR/input.txt"
        else
            echo "⚠ Failed to fetch input: $INPUT"
        fi
    else
        echo "⚠ Fetch script not found at $FETCH_SCRIPT"
    fi

    if [ -f "$TASK_CACHE" ]; then
        echo "✓ Using cached task (shared across all languages)"
        "$FETCH_SCRIPT" "$DAY" task > "$DAY_DIR/task.txt" 2>/dev/null || \
        (sed 's/<[^>]*>//g' "$TASK_CACHE" | \
        sed 's/&lt;/</g; s/&gt;/>/g; s/&amp;/\&/g; s/&quot;/"/g; s/&#39;/'"'"'/g' | \
        sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | \
        grep -v '^$' > "$DAY_DIR/task.txt" || true)
    elif [ -f "$FETCH_SCRIPT" ]; then
        echo "Fetching task from Advent of Code..."
        if TASK=$("$FETCH_SCRIPT" "$DAY" task 2>/dev/null); then
            echo "$TASK" > "$DAY_DIR/task.txt"
            echo "✓ Task saved to $DAY_DIR/task.txt"
        else
            echo "⚠ Failed to fetch task"
        fi
    else
        echo "⚠ Fetch script not found at $FETCH_SCRIPT"
    fi
fi

echo ""
echo "Done! $DAY_DIR created"
[ -z "$TASK_FILE" ] && [ -z "$FETCH_DATA" ] && echo "  Edit $DAY_DIR/input.txt and $DAY_DIR/task.txt"
echo ""
echo "To run:"
echo "  julia day-${DAY}/src/solution.jl"
echo ""
echo "To test:"
echo "  julia --project -e 'using Test; include(\"day-${DAY}/src/solution.jl\")'"
