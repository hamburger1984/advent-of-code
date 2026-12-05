#!/bin/bash

# Generate test files from parsed examples
# Usage: .aoc-generate-tests.sh <language> <day-dir> <examples-json>

set -e

LANG=$1
DAY_DIR=$2
EXAMPLES_JSON=$3

if [ $# -lt 3 ]; then
    echo "Usage: $0 <language> <day-dir> <examples-json>"
    echo "Example: $0 go day-1 '{\"part1\":[{...}],\"part2\":[...]}'"
    exit 1
fi

# Extract examples using jq or python
extract_example() {
    local part=$1
    local field=$2

    if command -v jq &> /dev/null; then
        echo "$EXAMPLES_JSON" | jq -r ".${part}[0].${field} // \"\"" 2>/dev/null || echo ""
    elif command -v python3 &> /dev/null; then
        echo "$EXAMPLES_JSON" | python3 -c "
import sys, json
data = json.load(sys.stdin)
part = data.get('$part', [])
if part and len(part) > 0:
    print(part[0].get('$field', ''))
" 2>/dev/null || echo ""
    else
        echo ""
    fi
}

PART1_INPUT=$(extract_example "part1" "input")
PART1_ANSWER=$(extract_example "part1" "answer")
PART2_INPUT=$(extract_example "part2" "input")
PART2_ANSWER=$(extract_example "part2" "answer")

case $LANG in
    go)
        # Generate Go tests
        cat > "$DAY_DIR/main_test.go" << 'EOF'
package main

import (
	"testing"
)

func TestPart1(t *testing.T) {
	input := `PART1_INPUT_PLACEHOLDER`

	result := part1(input)
	expected := "PART1_ANSWER_PLACEHOLDER"

	if result != expected {
		t.Errorf("part1() = %v, want %v", result, expected)
	}
}

func TestPart2(t *testing.T) {
	input := `PART2_INPUT_PLACEHOLDER`

	result := part2(input)
	expected := "PART2_ANSWER_PLACEHOLDER"

	if result != expected {
		t.Errorf("part2() = %v, want %v", result, expected)
	}
}

func BenchmarkPart1(b *testing.B) {
	for i := 0; i < b.N; i++ {
		part1(input)
	}
}

func BenchmarkPart2(b *testing.B) {
	for i := 0; i < b.N; i++ {
		part2(input)
	}
}
EOF

        # Replace placeholders
        if [ -n "$PART1_INPUT" ]; then
            # Use perl for multi-line replacement
            perl -i -pe "s|PART1_INPUT_PLACEHOLDER|${PART1_INPUT}|g" "$DAY_DIR/main_test.go"
        fi
        if [ -n "$PART1_ANSWER" ]; then
            sed -i '' "s/PART1_ANSWER_PLACEHOLDER/${PART1_ANSWER}/g" "$DAY_DIR/main_test.go"
        fi
        if [ -n "$PART2_INPUT" ]; then
            perl -i -pe "s|PART2_INPUT_PLACEHOLDER|${PART2_INPUT}|g" "$DAY_DIR/main_test.go"
        fi
        if [ -n "$PART2_ANSWER" ]; then
            sed -i '' "s/PART2_ANSWER_PLACEHOLDER/${PART2_ANSWER}/g" "$DAY_DIR/main_test.go"
        fi
        ;;

    zig)
        # Update Zig lib.zig tests
        if [ -f "$DAY_DIR/src/lib.zig" ]; then
            # Create temp file with updated tests
            cat > "$DAY_DIR/src/lib.zig.tmp" << 'EOF'
const std = @import("std");
const testing = std.testing;

pub fn part1(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    _ = allocator;
    _ = input;
    return error.NotImplemented;
}

pub fn part2(allocator: std.mem.Allocator, input: []const u8) ![]const u8 {
    _ = allocator;
    _ = input;
    return error.NotImplemented;
}

test "part1 example" {
    const input =
        \\PART1_INPUT_PLACEHOLDER
    ;
    const result = try part1(testing.allocator, input);
    defer testing.allocator.free(result);
    try testing.expectEqualStrings("PART1_ANSWER_PLACEHOLDER", result);
}

test "part2 example" {
    const input =
        \\PART2_INPUT_PLACEHOLDER
    ;
    const result = try part2(testing.allocator, input);
    defer testing.allocator.free(result);
    try testing.expectEqualStrings("PART2_ANSWER_PLACEHOLDER", result);
}
EOF
            # Replace placeholders
            if [ -n "$PART1_INPUT" ]; then
                # For Zig, need to handle multi-line with \\ prefix
                ZIG_INPUT=$(echo "$PART1_INPUT" | sed 's/^/\\\\/g')
                perl -i -pe "s|PART1_INPUT_PLACEHOLDER|${ZIG_INPUT}|g" "$DAY_DIR/src/lib.zig.tmp"
            fi
            if [ -n "$PART1_ANSWER" ]; then
                sed -i '' "s/PART1_ANSWER_PLACEHOLDER/${PART1_ANSWER}/g" "$DAY_DIR/src/lib.zig.tmp"
            fi
            if [ -n "$PART2_INPUT" ]; then
                ZIG_INPUT=$(echo "$PART2_INPUT" | sed 's/^/\\\\/g')
                perl -i -pe "s|PART2_INPUT_PLACEHOLDER|${ZIG_INPUT}|g" "$DAY_DIR/src/lib.zig.tmp"
            fi
            if [ -n "$PART2_ANSWER" ]; then
                sed -i '' "s/PART2_ANSWER_PLACEHOLDER/${PART2_ANSWER}/g" "$DAY_DIR/src/lib.zig.tmp"
            fi

            mv "$DAY_DIR/src/lib.zig.tmp" "$DAY_DIR/src/lib.zig"
        fi
        ;;

    csharp)
        # Regenerate C# inline tests in Program.cs (supports multiple example pairs per part)
        if [ -f "$DAY_DIR/Program.cs" ]; then
            FILE="$DAY_DIR/Program.cs"
            MARKER="// Test examples - auto-generated from task description"
            LINE_COUNT=$(grep -n "^${MARKER}" "$FILE" | head -1 | cut -d: -f1)
            head -n "$((LINE_COUNT - 1))" "$FILE" > "$FILE.new"

            cat >> "$FILE.new" << 'CSHARP_EOF'
// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    static readonly (string Input, string Expected)[] Part1Examples =
    {
__PART1_EXAMPLES__
    };

    static readonly (string Input, string Expected)[] Part2Examples =
    {
__PART2_EXAMPLES__
    };

    public static void RunTests()
    {
        RunPart1Tests();
        RunPart2Tests();
        Console.WriteLine("All tests passed!");
    }

    static void RunPart1Tests()
    {
        for (int i = 0; i < Part1Examples.Length; i++)
        {
            var input = Part1Examples[i].Input;
            var expected = Part1Examples[i].Expected;
            var result = Solution.Part1(input);
            if (result != expected)
                throw new Exception($"Part 1 test failed: expected '{expected}', got '{result}'");

            Console.WriteLine("✓ Part 1 test passed");
        }
    }

    static void RunPart2Tests()
    {
        for (int i = 0; i < Part2Examples.Length; i++)
        {
            var input = Part2Examples[i].Input;
            var expected = Part2Examples[i].Expected;
            var result = Solution.Part2(input);
            if (result != expected)
                throw new Exception($"Part 2 test failed: expected '{expected}', got '{result}'");

            Console.WriteLine("✓ Part 2 test passed");
        }
    }
}
#endif
CSHARP_EOF

            PART1_BODY_FILE=$(mktemp)
            PART2_BODY_FILE=$(mktemp)
            printf '%s' "$EXAMPLES_JSON" | python3 -c '
import sys, json
data = json.load(sys.stdin)
bodies = {}
for part in ("part1", "part2"):
    lines = []
    for ex in data.get(part) or []:
        inp = ex.get("input") or ""
        ans = ex.get("answer") or ""
        vs = "@\"" + inp.replace("\"", "\"\"") + "\""
        lines.append("        (" + vs + ", \"" + ans + "\"),")
    body = "\n".join(lines)
    if body:
        body += "\n"
    bodies[part] = body
with open("'"$PART1_BODY_FILE"'", "w") as f:
    f.write(bodies.get("part1", ""))
with open("'"$PART2_BODY_FILE"'", "w") as f:
    f.write(bodies.get("part2", ""))
'

            awk -v p1_file="$PART1_BODY_FILE" -v p2_file="$PART2_BODY_FILE" '
                { lines[++n] = $0 }
                END {
                    for (i = 1; i <= n; i++) {
                        if (lines[i] == "__PART1_EXAMPLES__") {
                            while ((getline line < p1_file) > 0) print line
                            close(p1_file)
                            continue
                        }
                        if (lines[i] == "__PART2_EXAMPLES__") {
                            while ((getline line < p2_file) > 0) print line
                            close(p2_file)
                            continue
                        }
                        print lines[i]
                    }
                }
            ' "$FILE.new" > "$DAY_DIR/Program.cs"
            rm -f "$FILE.new"
            rm -f "$PART1_BODY_FILE" "$PART2_BODY_FILE"

            echo "✓ Tests updated in Program.cs"
        fi
        ;;

    swift)
        # Generate Swift tests
        cat > "$DAY_DIR/Tests/SolutionTests.swift" << 'EOF'
import XCTest
@testable import day

final class SolutionTests: XCTestCase {
    func testPart1Example() throws {
        let input = """
PART1_INPUT_PLACEHOLDER
"""
        let result = Solution.part1(input)
        XCTAssertEqual(result, "PART1_ANSWER_PLACEHOLDER")
    }

    func testPart2Example() throws {
        let input = """
PART2_INPUT_PLACEHOLDER
"""
        let result = Solution.part2(input)
        XCTAssertEqual(result, "PART2_ANSWER_PLACEHOLDER")
    }
}
EOF

        # Replace placeholders
        if [ -n "$PART1_INPUT" ]; then
            perl -i -pe "s|PART1_INPUT_PLACEHOLDER|${PART1_INPUT}|g" "$DAY_DIR/Tests/SolutionTests.swift"
        fi
        if [ -n "$PART1_ANSWER" ]; then
            sed -i '' "s/PART1_ANSWER_PLACEHOLDER/${PART1_ANSWER}/g" "$DAY_DIR/Tests/SolutionTests.swift"
        fi
        if [ -n "$PART2_INPUT" ]; then
            perl -i -pe "s|PART2_INPUT_PLACEHOLDER|${PART2_INPUT}|g" "$DAY_DIR/Tests/SolutionTests.swift"
        fi
        if [ -n "$PART2_ANSWER" ]; then
            sed -i '' "s/PART2_ANSWER_PLACEHOLDER/${PART2_ANSWER}/g" "$DAY_DIR/Tests/SolutionTests.swift"
        fi
        ;;

    kotlin)
        # Generate Kotlin tests
        cat > "$DAY_DIR/src/test/kotlin/SolutionTest.kt" << 'EOF'
import org.junit.jupiter.api.Test
import kotlin.test.assertEquals

class SolutionTest {
    @Test
    fun `part1 example`() {
        val input = """
PART1_INPUT_PLACEHOLDER
        """.trimIndent()

        val result = part1(input)
        assertEquals("PART1_ANSWER_PLACEHOLDER", result)
    }

    @Test
    fun `part2 example`() {
        val input = """
PART2_INPUT_PLACEHOLDER
        """.trimIndent()

        val result = part2(input)
        assertEquals("PART2_ANSWER_PLACEHOLDER", result)
    }
}
EOF

        # Replace placeholders
        if [ -n "$PART1_INPUT" ]; then
            perl -i -pe "s|PART1_INPUT_PLACEHOLDER|${PART1_INPUT}|g" "$DAY_DIR/src/test/kotlin/SolutionTest.kt"
        fi
        if [ -n "$PART1_ANSWER" ]; then
            sed -i '' "s/PART1_ANSWER_PLACEHOLDER/${PART1_ANSWER}/g" "$DAY_DIR/src/test/kotlin/SolutionTest.kt"
        fi
        if [ -n "$PART2_INPUT" ]; then
            perl -i -pe "s|PART2_INPUT_PLACEHOLDER|${PART2_INPUT}|g" "$DAY_DIR/src/test/kotlin/SolutionTest.kt"
        fi
        if [ -n "$PART2_ANSWER" ]; then
            sed -i '' "s/PART2_ANSWER_PLACEHOLDER/${PART2_ANSWER}/g" "$DAY_DIR/src/test/kotlin/SolutionTest.kt"
        fi
        ;;

    dingo)
        # Dingo transpiles to Go, so tests would be written in Go after transpilation
        # For now, users can write Go-style tests manually
        echo "Dingo test generation not yet implemented (write Go tests after transpiling)"
        ;;

    *)
        echo "Unknown language: $LANG"
        exit 1
        ;;
esac

echo "Tests generated for $LANG in $DAY_DIR"
