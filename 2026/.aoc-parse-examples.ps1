# Advent of Code Example Parser (PowerShell)
# Extracts example inputs and expected answers from task descriptions

param(
    [Parameter(Mandatory=$false, Position=0)]
    [string]$TaskFile,

    [Parameter(Position=1)]
    [ValidateSet('1', '2', 'all')]
    [string]$Part = 'all',

    [Parameter()]
    [switch]$InputOnly
)

$ErrorActionPreference = 'Stop'

if (-not $TaskFile) {
    Write-Host @"
Usage: .\.aoc-parse-examples.ps1 <task-file> [part] [-InputOnly]

Examples:
  .\.aoc-parse-examples.ps1 csharp/day-1/task.txt 1              # Parse Part 1
  .\.aoc-parse-examples.ps1 csharp/day-1/task.txt 2              # Parse Part 2
  .\.aoc-parse-examples.ps1 csharp/day-1/task.txt all            # Parse both (JSON)
  .\.aoc-parse-examples.ps1 csharp/day-1/task.txt 1 -InputOnly   # Just extract input
"@
    exit 1
}

if (-not (Test-Path $TaskFile)) {
    Write-Host "Error: Task file not found: $TaskFile" -ForegroundColor Red
    exit 1
}

# Extract example input from content
function Extract-ExampleInput {
    param([string]$Content)

    $lines = $Content -split "`n"
    $exampleInput = @()
    $inExample = $false
    $blankLineCount = 0

    foreach ($line in $lines) {
        # Start after "For example:" or similar
        if ($line -match "(?i)(for example:|same example|consider.*example|example.*(lists?|input|again))") {
            $inExample = $true
            continue
        }

        if ($inExample) {
            $trimmed = $line.Trim()

            # Skip initial empty lines
            if ($exampleInput.Count -eq 0 -and $trimmed -eq '') {
                continue
            }

            # Count consecutive blank lines
            if ($trimmed -eq '') {
                $blankLineCount++
                # Stop after 2 consecutive blank lines
                if ($blankLineCount -ge 2 -and $exampleInput.Count -gt 0) {
                    break
                }
                continue
            } else {
                $blankLineCount = 0
            }

            # Stop if we hit clear prose explaining the example (not the example itself)
            if ($trimmed -match "^(Each line|This means|After|The .* would|In this example, these|Data could|To help|In total|How many|Your task|What)") {
                break
            }

            # Collect the line
            $exampleInput += $line
        }
    }

    # Clean up - trim trailing empty lines
    while ($exampleInput.Count -gt 0 -and $exampleInput[-1].Trim() -eq '') {
        $exampleInput = $exampleInput[0..($exampleInput.Count - 2)]
    }

    # Join and return
    $result = $exampleInput -join "`n"
    return $result.Trim()
}

# Extract answer from content
function Extract-ExampleAnswer {
    param([string]$Content)

    # Pattern: "In total, there are X"
    if ($Content -match "(?i)in total.{0,30}there (?:are|is) (\d+)") {
        return $matches[1]
    }

    # Pattern: "total distance of 11!" or similar
    if ($Content -match "total [a-z]+ of (\d+)") {
        return $matches[1]
    }

    # Pattern: "similarity score... is 31"
    if ($Content -match "(?i)score.{0,50}is (\d+)") {
        return $matches[1]
    }

    # Pattern: "answer is X" or "result is X"
    if ($Content -match "(?i)(answer|result).{0,10}is (\d+)") {
        return $matches[2]
    }

    # Fallback: look for number followed by ! or period in prose
    if ($Content -match "(\d+)[!.]") {
        return $matches[1]
    }

    return "UNKNOWN"
}

# Read the task file
$taskContent = Get-Content $TaskFile -Raw -Encoding UTF8

# Split into Part 1 and Part 2
if ($taskContent -match "--- Part Two ---") {
    $parts = $taskContent -split "--- Part Two ---", 2
    $part1Content = $parts[0]
    $part2Content = "--- Part Two ---" + $parts[1]
}
else {
    $part1Content = $taskContent
    $part2Content = ""
}

# Parse based on requested part
switch ($Part) {
    '1' {
        $input = Extract-ExampleInput $part1Content

        if ($InputOnly) {
            $input
        }
        else {
            $answer = Extract-ExampleAnswer $part1Content

            if ($input) {
                # Escape for JSON
                $escapedInput = $input -replace '\\', '\\' -replace '"', '\"' -replace "`n", '\n' -replace "`r", ''
                "[{`"input`":`"$escapedInput`",`"answer`":`"$answer`"}]"
            }
            else {
                "[]"
            }
        }
    }

    '2' {
        if (-not $part2Content) {
            "[]"
        }
        else {
            $input = Extract-ExampleInput $part2Content

            if ($InputOnly) {
                $input
            }
            else {
                $answer = Extract-ExampleAnswer $part2Content

                if ($input) {
                    # Escape for JSON
                    $escapedInput = $input -replace '\\', '\\' -replace '"', '\"' -replace "`n", '\n' -replace "`r", ''
                    "[{`"input`":`"$escapedInput`",`"answer`":`"$answer`"}]"
                }
                else {
                    "[]"
                }
            }
        }
    }

    'all' {
        $input1 = Extract-ExampleInput $part1Content
        $answer1 = Extract-ExampleAnswer $part1Content

        if ($part2Content) {
            $input2 = Extract-ExampleInput $part2Content
            $answer2 = Extract-ExampleAnswer $part2Content
        }
        else {
            $input2 = ""
            $answer2 = ""
        }

        # Build JSON manually
        $json = "{"
        $json += "`n  `"part1`": "

        if ($input1) {
            $escapedInput1 = $input1 -replace '\\', '\\' -replace '"', '\"' -replace "`n", '\n' -replace "`r", ''
            $json += "[{`"input`":`"$escapedInput1`",`"answer`":`"$answer1`"}]"
        }
        else {
            $json += "[]"
        }

        $json += ","
        $json += "`n  `"part2`": "

        if ($input2) {
            $escapedInput2 = $input2 -replace '\\', '\\' -replace '"', '\"' -replace "`n", '\n' -replace "`r", ''
            $json += "[{`"input`":`"$escapedInput2`",`"answer`":`"$answer2`"}]"
        }
        else {
            $json += "[]"
        }

        $json += "`n}"
        $json
    }
}
