# C# TDD Watch Mode
# Uses dotnet watch run (built-in)

param(
    [Parameter(Mandatory=$false, Position=0)]
    [int]$Day
)

$ErrorActionPreference = 'Stop'

function Write-ColorOutput {
    param(
        [string]$Message,
        [string]$Color = 'White'
    )
    Write-Host $Message -ForegroundColor $Color
}

if (-not $Day) {
    Write-Host @"
Usage: .\watch.ps1 <day-number>
Example: .\watch.ps1 1
"@
    exit 1
}

$DAY_DIR = "day-$Day"

if (-not (Test-Path $DAY_DIR)) {
    Write-ColorOutput "Error: $DAY_DIR not found" Red
    exit 1
}

Write-Host "🔍 C# Watch Mode for $DAY_DIR"
Write-Host ""

Push-Location $DAY_DIR

try {
    # C# doesn't have built-in tests in the template yet
    # For now, just run the program on changes
    Write-ColorOutput "⚠️  Test framework not yet configured for C#" Yellow
    Write-Host "Running program on file changes..."
    Write-Host ""

    dotnet watch run
}
finally {
    Pop-Location
}
