#if DEBUG
// Run tests first in debug mode
using System.Diagnostics;

Tests.RunTests();
Console.WriteLine();
#endif

var input = File.ReadAllText("input.txt").TrimEnd();

Console.WriteLine($"Part 1: {Solution.Part1(input)}");
Console.WriteLine($"Part 2: {Solution.Part2(input)}");

static class Solution
{
    internal static bool IsTree(this bool[] bitmap, int x, int y, int w)
    {
        var index = y * w + x;
        return index < bitmap.Length && bitmap[index];
    }

    public static string Part1(string input)
    {
        var w = input.IndexOf('\n');
        var bitmap = input.Where(c => c == '.' || c == '#').Select(c => c == '#').ToArray();

        var h = bitmap.Length / w;
        Debug.Assert(w == h);

        var quads = 0;

        for (var y0 = 0; y0 < h - 1; y0++)
            for (var x0 = 0; x0 < w - 1; x0++)
            {
                if (!bitmap.IsTree(x0, y0, w)) continue;

                for (var n = 1; n < w - x0 && n < h - y0; n++)
                {
                    var x1 = x0 + n;
                    var y1 = y0;
                    var x2 = x1;
                    var y2 = y0 + n;
                    var x3 = x0;
                    var y3 = y2;
                    if (bitmap.IsTree(x1, y1, w) && bitmap.IsTree(x2, y2, w) && bitmap.IsTree(x3, y3, w))
                    {
                        quads++;
                    }
                }
            }

        return quads.ToString();
    }
    public static string Part2(string input)
    {
        // TODO: Implement part 2
        throw new NotImplementedException();
    }
}

// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    static readonly (string Input, string Expected)[] Part1Examples =
    {
        // 1
(@"#...#
.....
.....
.....
#...#", "1"),
// 2
(@".#..#
.....
.....
.#..#
.....", "1"),
// 3
(@".....
.....
.##..
.##..
.....", "1"),
// 4
(@"#.###
.##.#
##.##
.#.#.
.##.#", "1"),

// 5
(@"#..#
.##.
.##.
#..#", "2"),
// 6
(@"#...#
.....
..#.#
.....
#.#.#","2"),
// 7
(@"#...#..
.......
..#...#
.......
#...#..
.......
..#...#","2"),
// 8
(@".##..
.##.#
.....
#.##.
..##.","2"),

// 9
(@"#.#.#
.....
#.#.#
.....
#.#.#","5"),

// 10
(@"#####
#####
#####
#####
#####","30"),
    };

    static readonly (string Input, string Expected)[] Part2Examples =
    {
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
                throw new Exception($"Part 1.{i + 1} test failed: expected '{expected}', got '{result}'");

            Console.WriteLine($"✓ Part 1.{i + 1} test passed");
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
