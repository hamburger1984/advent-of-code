# Helper script to save pasted task content to task.txt (PowerShell)
# Usage: .\.aoc-paste-task.ps1 <day> <language> [-TaskFile <path>]

param(
    [Parameter(Mandatory=$false, Position=0)]
    [int]$Day,

    [Parameter(Mandatory=$false, Position=1)]
    [string]$Language,

    [Parameter()]
    [string]$TaskFile
)

$ErrorActionPreference = 'Stop'

if (-not $Day -or -not $Language) {
    Write-Host @"
Usage: .\.aoc-paste-task.ps1 <day> <language> [-TaskFile <path>]

Examples:
  .\.aoc-paste-task.ps1 5 zig      # Save pasted task content to zig\day-5\task.txt (from stdin)
  .\.aoc-paste-task.ps1 5 csharp -TaskFile task.txt  # Save pasted task content from file
"@
    exit 1
}

if ($Day -lt 1 -or $Day -gt 25) {
    Write-Host "Error: Day must be between 1 and 25" -ForegroundColor Red
    exit 1
}

$DAY_DIR = Join-Path $Language "day-$Day"

if (-not (Test-Path $DAY_DIR)) {
    Write-Host "Error: Directory $DAY_DIR not found" -ForegroundColor Red
    exit 1
}

# Read task content from file or stdin
if ($TaskFile) {
    if (-not (Test-Path $TaskFile)) {
        Write-Host "Error: Task file not found: $TaskFile" -ForegroundColor Red
        exit 1
    }
    $taskContent = Get-Content $TaskFile -Raw -Encoding UTF8
}
else {
    Write-Host "Waiting for pasted task content..." -ForegroundColor Cyan
    $taskContent = [Console]::In.ReadToEnd()
}

$taskContent = ($taskContent -replace "`r`n", "`n").Trim()
$taskContent = ($taskContent -split "`n" | ForEach-Object { $_.Trim() } | Where-Object { $_ }) -join "`n"

if ([string]::IsNullOrWhiteSpace($taskContent)) {
    Write-Host "Error: Task content is empty" -ForegroundColor Red
    exit 1
}

Set-Content -Path (Join-Path $DAY_DIR "task.txt") -Value $taskContent -NoNewline

Write-Host "Task saved to $DAY_DIR\task.txt"
