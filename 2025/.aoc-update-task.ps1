# Helper script to update task.txt with Part 2 after solving Part 1
# Usage: .\.aoc-update-task.ps1 <day> <language>

param(
    [Parameter(Mandatory=$false, Position=0)]
    [int]$Day,

    [Parameter(Mandatory=$false, Position=1)]
    [string]$Language
)

$ErrorActionPreference = 'Stop'

$FETCH_SCRIPT = Join-Path $PSScriptRoot ".aoc-fetch.ps1"
$HOME_DIR = [System.Environment]::GetFolderPath('UserProfile')
$CACHE_DIR = Join-Path $HOME_DIR ".aoc-cache" | Join-Path -ChildPath "2025"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    Write-Host $Message -ForegroundColor $Color
}

if (-not $Day -or -not $Language) {
    Write-Host @"
Usage: .\.aoc-update-task.ps1 <day> <language>

Examples:
  .\.aoc-update-task.ps1 5 zig      # Update zig/day-5/task.txt with Part 2
  .\.aoc-update-task.ps1 5 csharp   # Update csharp/day-5/task.txt with Part 2
  .\.aoc-update-task.ps1 5 go       # Update go/day-5/task.txt with Part 2

Run this after you've correctly solved Part 1 and Part 2 is available
"@
    exit 1
}

$DAY_DIR = Join-Path $PSScriptRoot "$Language\day-$Day"

if (-not (Test-Path $DAY_DIR)) {
    Write-ColorOutput "Error: Directory $DAY_DIR not found" Red
    exit 1
}

Write-ColorOutput "Fetching Part 2 task for day $Day..." Cyan

# Check cache first
$TASK2_CACHE = Join-Path $CACHE_DIR "day${Day}_task_part2.html"

if (Test-Path $FETCH_SCRIPT) {
    # Use fetch script for proper formatting
    if (Test-Path $TASK2_CACHE) {
        Write-ColorOutput "✓ Using cached Part 2 task" Green
    }

    try {
        $task = & $FETCH_SCRIPT -Day $Day -Mode task2 2>$null
        if ($task) {
            $taskFile = Join-Path $DAY_DIR "task.txt"
            Set-Content -Path $taskFile -Value $task
            Write-ColorOutput "✓ Updated $DAY_DIR\task.txt with Part 2" Green
        }
        else {
            Write-ColorOutput "⚠ Could not fetch Part 2. Have you solved Part 1 yet?" Yellow
            Write-Host ""
            Write-Host "Part 2 only becomes available after you submit the correct answer for Part 1."
            exit 1
        }
    }
    catch {
        Write-ColorOutput "⚠ Could not fetch Part 2. Have you solved Part 1 yet?" Yellow
        Write-Host ""
        Write-Host "Part 2 only becomes available after you submit the correct answer for Part 1."
        exit 1
    }
}
else {
    Write-ColorOutput "Error: Fetch script not found at $FETCH_SCRIPT" Red
    exit 1
}
