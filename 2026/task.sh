#!/bin/bash

# Advent of Code 2026 - Task workflow helper
# Create, update, and commit task files for different languages and days
# from the root of the 2026 folder.

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(dirname "$SCRIPT_DIR")"

usage() {
    echo "Usage: $0 <command> <day> <language> [task-file]"
    echo ""
    echo "Commands:"
    echo "  create <day> <language> [task-file]   Create task.txt for a day"
    echo "  update <day> <language> [task-file]   Update task.txt for a day"
    echo "  commit <day> <language> [message]     Commit task.txt for a day"
    exit 1
}

if [ -z "$1" ]; then
    usage
fi

cmd=$1
shift
day=$1
language=$2
task_file=${3:-}

task_path="${SCRIPT_DIR}/${language}/day-${day}/task.txt"

case "$cmd" in
    create)
        create_script="${SCRIPT_DIR}/${language}/create-day.sh"
        if [ ! -f "$create_script" ]; then
            echo "Error: create-day script not found for language: ${language}" >&2
            exit 1
        fi
        cd "${SCRIPT_DIR}/${language}"
        if [ -n "$task_file" ]; then
            "$create_script" "$day" --task-file "$task_file"
        else
            "$create_script" "$day" --fetch
        fi
        cd - >/dev/null 2>&1 || true
        task_path="${SCRIPT_DIR}/${language}/day-${day}/task.txt"
        echo "Created task file: $task_path"
        ;;
    update)
        if [ -n "$task_file" ]; then
            mkdir -p "$(dirname "$task_path")"
            cp "$task_file" "$task_path"
            echo "Updated task file: $task_path"
        else
            "$SCRIPT_DIR/.aoc-fetch.sh" "$day" task > "$task_path"
            echo "Updated task file: $task_path"
        fi
        ;;
    commit)
        git -C "$REPO_ROOT" add -- "2026/${language}/day-${day}/task.txt"
        git -C "$REPO_ROOT" commit -m "${3:-"Update task for day ${day} in ${language}"}" -- "2026/${language}/day-${day}/task.txt"
        echo "Committed task file: 2026/${language}/day-${day}/task.txt"
        ;;
    *)
        usage
        ;;
esac
