#!/bin/bash

# Helper script to save pasted task content to task.txt
# Usage: ./.aoc-paste-task.sh <day> <language> [task-file]
#
# Task content can be pasted from the Advent of Code website, a chat
# message, an email, or any other source. Reads from a file (or stdin)
# and writes it to <language>/day-<day>/task.txt

set -e

CACHE_DIR="${HOME}/.aoc-cache/2026"

# Colors
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
BLUE='\033[0;34m'
NC='\033[0m'

if [ $# -lt 2 ]; then
    echo "Usage: $0 <day> <language> [task-file]"
    echo ""
    echo "Examples:"
    echo "  $0 5 zig      # Save pasted task content to zig/day-5/task.txt (from stdin)"
    echo "  $0 5 csharp ~/Downloads/day5-task.txt  # Save pasted task content from file"
    echo ""
    echo "Task content can be pasted from the Advent of Code website, a chat,"
    echo "an email, or any other source. If no task-file is given, the script"
    echo "reads from stdin (paste the content directly)."
    exit 1
fi

DAY=$1
LANG=$2
TASK_FILE=${3:-""}
DAY_DIR="${LANG}/day-${DAY}"

if ! [[ "$DAY" =~ ^[0-9]+$ ]] || [ "$DAY" -lt 1 ] || [ "$DAY" -gt 25 ]; then
    echo -e "${RED}Error: Day must be between 1 and 25${NC}"
    exit 1
fi

if [ ! -d "$DAY_DIR" ]; then
    echo -e "${RED}Error: Directory $DAY_DIR not found${NC}"
    exit 1
fi

# Read task content from file or stdin
if [ -n "$TASK_FILE" ]; then
    if [ ! -f "$TASK_FILE" ]; then
        echo -e "${RED}Error: Task file not found: $TASK_FILE${NC}"
        exit 1
    fi
    TASK_CONTENT=$(cat "$TASK_FILE")
else
    echo -e "${BLUE}Waiting for pasted task content (Ctrl+D when done)...${NC}"
    TASK_CONTENT=$(cat)
fi

TASK_CONTENT=$(echo "$TASK_CONTENT" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')
TASK_CONTENT=$(printf '%s\n' "$TASK_CONTENT" | awk '
    { lines[++n] = $0 }
    END {
        start = 0
        end = 0
        for (i = 1; i <= n; i++) {
            if (lines[i] ~ /^[ \t\r]*$/) { continue }
            if (start == 0) { start = i }
            end = i
        }
        for (i = start; i <= end; i++) { print lines[i] }
    }
')

if [ -z "$TASK_CONTENT" ]; then
    echo -e "${RED}Error: Task content is empty${NC}"
    exit 1
fi

echo "$TASK_CONTENT" > "$DAY_DIR/task.txt"

echo -e "${GREEN}✓ Task saved to $DAY_DIR/task.txt${NC}"
