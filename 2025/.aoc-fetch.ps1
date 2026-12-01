# Advent of Code Input/Task Fetcher (PowerShell)
# Respects AoC automation guidelines:
# - Rate limited (3 seconds between requests)
# - Caches all responses
# - Requires User-Agent with contact info
# - Uses session token for authentication
# - Handles Part 1 and Part 2 task fetching separately

param(
    [Parameter(Mandatory=$true, Position=0)]
    [int]$Day,

    [Parameter(Position=1)]
    [ValidateSet('input', 'task', 'task2', 'both')]
    [string]$Mode = 'both'
)

$ErrorActionPreference = 'Stop'

$YEAR = if ($env:AOC_YEAR) { $env:AOC_YEAR } else { 2025 }
$HOME_DIR = [System.Environment]::GetFolderPath('UserProfile')
$SESSION_FILE = Join-Path $HOME_DIR ".aoc-session"
$CACHE_DIR = Join-Path $HOME_DIR ".aoc-cache" | Join-Path -ChildPath $YEAR
$RATE_LIMIT_FILE = Join-Path $CACHE_DIR ".last-request"
$MIN_REQUEST_INTERVAL = 3  # 3 seconds between requests per AoC guidelines

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    Write-Host $Message -ForegroundColor $Color
}

function Show-Usage {
    Write-Host @"
Usage: .\.aoc-fetch.ps1 <day> [input|task|task2|both]

Examples:
  .\.aoc-fetch.ps1 1          # Fetch input and Part 1 task
  .\.aoc-fetch.ps1 1 input    # Fetch only input
  .\.aoc-fetch.ps1 1 task     # Fetch only Part 1 task
  .\.aoc-fetch.ps1 1 task2    # Fetch Part 2 task (after solving Part 1)
  .\.aoc-fetch.ps1 1 both     # Fetch input and Part 1 task

Note: Part 2 task only available after Part 1 is correctly solved

Setup:
  1. Log in to https://adventofcode.com using GitHub
  2. Open browser DevTools (F12) → Application/Storage → Cookies
  3. Copy the 'session' cookie value
  4. Save it: Set-Content -Path ~/.aoc-session -Value 'your-session-token'
"@
    exit 1
}

function Test-SessionFile {
    if (-not (Test-Path $SESSION_FILE)) {
        Write-ColorOutput "Error: Session file not found at $SESSION_FILE" Red
        Write-Host ""
        Write-Host "Setup instructions:"
        Write-Host "  1. Log in to https://adventofcode.com using GitHub"
        Write-Host "  2. Open browser DevTools (F12) → Application/Storage → Cookies"
        Write-Host "  3. Copy the 'session' cookie value"
        Write-Host "  4. Run: Set-Content -Path '$SESSION_FILE' -Value 'your-session-token'"
        exit 1
    }
}

function Invoke-RateLimit {
    if (-not (Test-Path $CACHE_DIR)) {
        New-Item -ItemType Directory -Path $CACHE_DIR -Force | Out-Null
    }

    if (Test-Path $RATE_LIMIT_FILE) {
        $lastRequest = [int](Get-Content $RATE_LIMIT_FILE)
        $now = [int][double]::Parse((Get-Date -UFormat %s))
        $elapsed = $now - $lastRequest

        if ($elapsed -lt $MIN_REQUEST_INTERVAL) {
            $waitTime = $MIN_REQUEST_INTERVAL - $elapsed
            Write-ColorOutput "Rate limiting: waiting ${waitTime}s..." Yellow
            Start-Sleep -Seconds $waitTime
        }
    }

    $now = [int][double]::Parse((Get-Date -UFormat %s))
    Set-Content -Path $RATE_LIMIT_FILE -Value $now
}

function Get-Input {
    param([int]$Day)

    $cacheFile = Join-Path $CACHE_DIR "day${Day}_input.txt"

    if (Test-Path $cacheFile) {
        Write-ColorOutput "Using cached input for day $Day" Green
        Get-Content $cacheFile -Raw
        return
    }

    Write-ColorOutput "Fetching input for day $Day from adventofcode.com..." Yellow
    Invoke-RateLimit

    $session = Get-Content $SESSION_FILE -Raw -Encoding UTF8
    $session = $session.Trim()
    $url = "https://adventofcode.com/$YEAR/day/$Day/input"

    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -ErrorAction Stop `
            -Headers @{ 'Cookie' = "session=$session" } `
            -UserAgent 'Mozilla/5.0 (compatible; advent-of-code-script/1.0; +https://github.com/hamburger1984/advent-of-code)'
        $content = $response.Content

        if (-not (Test-Path $CACHE_DIR)) {
            New-Item -ItemType Directory -Path $CACHE_DIR -Force | Out-Null
        }

        Set-Content -Path $cacheFile -Value $content -NoNewline
        Write-ColorOutput "Input cached successfully" Green
        $content
    }
    catch {
        Write-ColorOutput "Error: Failed to fetch input. Check your session token." Red
        Write-ColorOutput "Details: $($_.Exception.Message)" Red
        if ($_.Exception.Response) {
            Write-ColorOutput "Status Code: $($_.Exception.Response.StatusCode.value__)" Red
        }
        exit 1
    }
}

function Get-Task {
    param(
        [int]$Day,
        [int]$Part = 1
    )

    $cacheFile = Join-Path $CACHE_DIR "day${Day}_task_part${Part}.html"

    if (Test-Path $cacheFile) {
        Write-ColorOutput "Using cached Part $Part task for day $Day" Green
        Get-Content $cacheFile -Raw
        return
    }

    Write-ColorOutput "Fetching Part $Part task for day $Day from adventofcode.com..." Yellow
    Invoke-RateLimit

    $session = Get-Content $SESSION_FILE -Raw -Encoding UTF8
    $session = $session.Trim()
    $url = "https://adventofcode.com/$YEAR/day/$Day"

    try {
        $response = Invoke-WebRequest -Uri $url -UseBasicParsing -ErrorAction Stop `
            -Headers @{ 'Cookie' = "session=$session" } `
            -UserAgent 'Mozilla/5.0 (compatible; advent-of-code-script/1.0; +https://github.com/hamburger1984/advent-of-code)'
        $content = $response.Content

        if ($Part -eq 2) {
            if ($content -match "Part Two") {
                if (-not (Test-Path $CACHE_DIR)) {
                    New-Item -ItemType Directory -Path $CACHE_DIR -Force | Out-Null
                }
                Set-Content -Path $cacheFile -Value $content -NoNewline
                Write-ColorOutput "Part 2 task cached successfully" Green
                $content
            }
            else {
                Write-ColorOutput "Part 2 not yet available. Solve Part 1 first!" Cyan
                exit 1
            }
        }
        else {
            if (-not (Test-Path $CACHE_DIR)) {
                New-Item -ItemType Directory -Path $CACHE_DIR -Force | Out-Null
            }
            Set-Content -Path $cacheFile -Value $content -NoNewline
            Write-ColorOutput "Part 1 task cached successfully" Green
            $content
        }
    }
    catch {
        Write-ColorOutput "Error: Failed to fetch task. Check your session token." Red
        Write-ColorOutput "Details: $($_.Exception.Message)" Red
        if ($_.Exception.Response) {
            Write-ColorOutput "Status Code: $($_.Exception.Response.StatusCode.value__)" Red
        }
        exit 1
    }
}

function Convert-HtmlToText {
    param([string]$Html)

    # Remove HTML tags
    $text = $Html -replace '<[^>]*>', ''

    # Decode HTML entities
    $text = $text -replace '&lt;', '<'
    $text = $text -replace '&gt;', '>'
    $text = $text -replace '&amp;', '&'
    $text = $text -replace '&quot;', '"'
    $text = $text -replace '&#39;', "'"

    # Split into lines and process
    $lines = $text -split "`n"
    $output = @()
    $flag = $false

    foreach ($line in $lines) {
        $line = $line.Trim()

        if ($line -match '^--- Day \d+:') {
            $flag = $true
            # Split header from any text that follows
            if ($line -match '^(--- Day \d+: [^-]+ ---)(.*)$') {
                $output += $matches[1]
                $output += ""
                if ($matches[2].Trim()) {
                    $output += $matches[2].Trim()
                }
            }
            else {
                $output += $line
                $output += ""
            }
            continue
        }

        if ($flag) {
            # Stop at footer content
            if ($line -match '^You can also' -or
                $line -match '^\[Share' -or
                $line -match '^To play, please identify yourself' -or
                $line -match "^Although it hasn't changed") {
                break
            }

            # Separate Part Two with blank lines
            if ($line -match '^--- Part Two ---') {
                if ($line -match '^(--- Part Two ---)(.*)$') {
                    $output += ""
                    $output += ""
                    $output += $matches[1]
                    $output += ""
                    if ($matches[2].Trim()) {
                        $output += $matches[2].Trim()
                    }
                }
                else {
                    $output += ""
                    $output += ""
                    $output += $line
                    $output += ""
                }
                continue
            }

            if ($line) {
                $output += $line
            }
        }
    }

    $output -join "`n"
}

# Validate day
if ($Day -lt 1 -or $Day -gt 25) {
    Write-ColorOutput "Error: Day must be between 1 and 25" Red
    exit 1
}

Test-SessionFile

switch ($Mode) {
    'input' {
        Get-Input $Day
    }
    'task' {
        $html = Get-Task $Day 1
        Convert-HtmlToText $html
    }
    'task2' {
        $html = Get-Task $Day 2
        Convert-HtmlToText $html
    }
    'both' {
        $input = Get-Input $Day
        Write-Output $input
        Write-Output "---TASK---"
        $html = Get-Task $Day 1
        Convert-HtmlToText $html
    }
}
