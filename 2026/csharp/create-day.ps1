# Create a new C# Advent of Code day project
# Usage: .\create-day.ps1 <day-number> [-Fetch] [-TaskFile <path>]

param(
    [Parameter(Mandatory=$false, Position=0)]
    [int]$Day,

    [Parameter()]
    [switch]$Fetch,

    [Parameter()]
    [string]$TaskFile
)

$ErrorActionPreference = 'Stop'

$FETCH_SCRIPT = Join-Path $PSScriptRoot "..\\.aoc-fetch.ps1"
$HOME_DIR = [System.Environment]::GetFolderPath('UserProfile')
$CACHE_DIR = Join-Path $HOME_DIR ".aoc-cache" | Join-Path -ChildPath "2026"

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    Write-Host $Message -ForegroundColor $Color
}

if (-not $Day) {
    Write-Host @"
Usage: .\create-day.ps1 <day-number> [-Fetch] [-TaskFile <path>]
Example: .\create-day.ps1 1
Example: .\create-day.ps1 1 -Fetch  # Auto-fetch input and task
Example: .\create-day.ps1 1 -TaskFile task.md  # Use pasted task content
"@
    exit 1
}

$DAY_DIR = "day-$Day"

if (Test-Path $DAY_DIR) {
    Write-ColorOutput "Error: $DAY_DIR already exists" Red
    exit 1
}

Write-Host "Creating $DAY_DIR..."
Copy-Item -Path "template" -Destination $DAY_DIR -Recurse

# Rename project file
Move-Item -Path "$DAY_DIR\Day.csproj" -Destination "$DAY_DIR\Day$Day.csproj"

# Add to solution
dotnet sln add "$DAY_DIR\Day$Day.csproj"

# Fetch input and task if requested, or use pasted task content
if ($TaskFile) {
    if (-not (Test-Path $TaskFile)) {
        Write-ColorOutput "Error: Task file not found: $TaskFile" Red
        exit 1
    }
    Copy-Item -Path $TaskFile -Destination "$DAY_DIR\task.txt"
    Write-Host "Task copied from pasted content: $TaskFile"
}
elseif ($Fetch) {
    # Check if already cached (from another language)
    $INPUT_CACHE = Join-Path $CACHE_DIR "day${Day}_input.txt"
    $TASK_CACHE = Join-Path $CACHE_DIR "day${Day}_task_part1.html"

    if (Test-Path $INPUT_CACHE) {
        Write-ColorOutput "Using cached input (shared across all languages)" Green
        Copy-Item -Path $INPUT_CACHE -Destination "$DAY_DIR\input.txt"
    }
    elseif (Test-Path $FETCH_SCRIPT) {
        Write-Host "Fetching input from Advent of Code..."
        try {
            $input = & $FETCH_SCRIPT -Day $Day -Mode input 2>$null
            if ($input) {
                Set-Content -Path "$DAY_DIR\input.txt" -Value $input -NoNewline
                Write-ColorOutput "Input saved to $DAY_DIR\input.txt" Green
            }
            else {
                Write-ColorOutput "Failed to fetch input" Yellow
            }
        }
        catch {
            Write-ColorOutput "Failed to fetch input: $_" Yellow
        }
    }
    else {
        Write-ColorOutput "Fetch script not found at $FETCH_SCRIPT" Yellow
    }

    if (Test-Path $TASK_CACHE) {
        Write-ColorOutput "Using cached task (shared across all languages)" Green
        # Use the fetch script to properly format the task
        try {
            $task = & $FETCH_SCRIPT -Day $Day -Mode task 2>$null
            if ($task) {
                Set-Content -Path "$DAY_DIR\task.txt" -Value $task
            }
        }
        catch {
            # Fallback: simple HTML stripping
            $html = Get-Content $TASK_CACHE -Raw
            $text = $html -replace '<[^>]*>', ''
            $text = $text -replace '&lt;', '<'
            $text = $text -replace '&gt;', '>'
            $text = $text -replace '&amp;', '&'
            $text = $text -replace '&quot;', '"'
            $text = $text -replace '&#39;', "'"
            Set-Content -Path "$DAY_DIR\task.txt" -Value $text.Trim()
        }
    }
    elseif (Test-Path $FETCH_SCRIPT) {
        Write-Host "Fetching task from Advent of Code..."
        try {
            $task = & $FETCH_SCRIPT -Day $Day -Mode task 2>$null
            if ($task) {
                Set-Content -Path "$DAY_DIR\task.txt" -Value $task
                Write-ColorOutput "Task saved to $DAY_DIR\task.txt" Green
            }
            else {
                Write-ColorOutput "Failed to fetch task" Yellow
            }
        }
        catch {
            Write-ColorOutput "Failed to fetch task" Yellow
        }
    }
    else {
        Write-ColorOutput "Fetch script not found at $FETCH_SCRIPT" Yellow
    }

    # Extract examples from task if available
    if (Test-Path "$DAY_DIR\task.txt") {
        $PARSE_SCRIPT = Join-Path $PSScriptRoot "..\\.aoc-parse-examples.ps1"

        if (Test-Path $PARSE_SCRIPT) {
            Write-Host "Extracting examples from task..."
            try {
                $exampleInput = & $PARSE_SCRIPT -TaskFile "$DAY_DIR\task.txt" -Part 1 -InputOnly 2>$null
                if ($exampleInput) {
                    Set-Content -Path "$DAY_DIR\example.txt" -Value $exampleInput -Encoding UTF8
                    Write-ColorOutput "Example input saved to $DAY_DIR\example.txt" Green

                    # Also try to get the expected answer
                    $examplesJson = & $PARSE_SCRIPT -TaskFile "$DAY_DIR\task.txt" -Part 1 2>$null
                    if ($examplesJson) {
                        $examples = $examplesJson | ConvertFrom-Json
                        if ($examples -and $examples.Count -gt 0 -and $examples[0].answer -ne "UNKNOWN") {
                            $answer = $examples[0].answer
                            Write-ColorOutput "Expected answer for Part 1: $answer" Green
                        }
                    }
                }
            }
            catch {
                Write-ColorOutput "Could not parse examples from task" Yellow
            }
        }
    }
}

Write-Host ""
Write-Host "Done! $DAY_DIR created and added to solution" -ForegroundColor Green
if (-not $TaskFile -and -not $Fetch) {
    Write-Host "  Edit $DAY_DIR\input.txt and $DAY_DIR\task.txt"
}
Write-Host ""
Write-Host "To run:"
Write-Host "  cd $DAY_DIR && dotnet run"
Write-Host ""
Write-Host "To run with release optimizations:"
Write-Host "  cd $DAY_DIR && dotnet run -c Release"
