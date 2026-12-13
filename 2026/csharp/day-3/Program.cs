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

    internal static bool IsTree(this bool[] bitmap, (int x, int y) point, int w)
    {
        var index = point.ToIndex(w); ;
        return index >= 0 && index < bitmap.Length && bitmap[index];
    }

    internal static int ToIndex(this (int x, int y) point, int w)
    {
        return point.y * w + point.x;
    }

    internal static (int x, int y) ToPoint(this int index, int w)
    {
        return (index % w, index / w); ;
    }

    internal static bool OutOfBounds(this (int x, int y) point, int w, int h)
    {
        if (point.x < 0 || point.y < 0) return true;

        if (point.x >= w || point.y >= h) return true;

        return false;
    }

    internal static string Ordered(this int[] values)
    {
        return string.Join('_', values.Order().Select(i => i.ToString()));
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
        Console.WriteLine(input);

        var w = input.IndexOf('\n');
        var bitmap = input.Where(c => c == '.' || c == '#').Select(c => c == '#').ToArray();
        var h = bitmap.Length / w;
        Debug.Assert(w == h);

        var treeIdx = new List<int>();

        for (var i = 0; i < bitmap.Length; i++)
        {
            if (!bitmap[i]) continue;

            treeIdx.Add(i);
        }

        var quads = new HashSet<string>();

        for (var i = 0; i < treeIdx.Count - 1; i++)
        {
            var idx1 = treeIdx[i];
            var p1 = idx1.ToPoint(w);

            for (var j = i + 1; j < treeIdx.Count; j++)
            {
                var idx2 = treeIdx[j];
                var p2 = idx2.ToPoint(w);

                // dx, dy for coordinates of idx1 and idx2
                var dx = idx2 % w - idx1 % w;
                var dy = idx2 / w - idx1 / w;

                var check1_1 = (x: p1.x + dy, y: p1.y - dx);
                var check1_2 = (x: p2.x + dy, y: p2.y - dx);

                if (!check1_1.OutOfBounds(w, h) && !check1_2.OutOfBounds(w, h) &&
                    bitmap.IsTree(check1_1, w) && bitmap.IsTree(check1_2, w))
                {
                    quads.Add(Ordered([idx1, idx2, check1_1.ToIndex(w), check1_2.ToIndex(w)]));
                }
            }
        }

        // iterate over all edges
        // 1. find distance and direction
        // 2. check, if in any 90° direction from both start and end there is another tree
        // 3. deduplicate, because we will find the same square from all the edges

        return quads.Count.ToString();
    }
}

// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    static readonly (string Input, string Expected)[] Part1Examples =
    {
        // 1 - 4
(@"#...#
.....
.....
.....
#...#", "1"),
(@".#..#
.....
.....
.#..#
.....", "1"),
(@".....
.....
.##..
.##..
.....", "1"),
(@"#.###
.##.#
##.##
.#.#.
.##.#", "1"),

// 5 - 8
(@"#..#
.##.
.##.
#..#", "2"),
(@"#...#
.....
..#.#
.....
#.#.#","2"),
(@"#...#..
.......
..#...#
.......
#...#..
.......
..#...#","2"),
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
(@"#...#
.....
.....
.....
#...#", "1"),
(@".#...
....#
.....
#....
...#.", "1"),
(@"..#..
.....
#...#
.....
..#..", "1"),
(@"....#..
.......
#......
.......
......#
.......
..#....", "1"),
(@"#..#..#
.......
.......
#..#..#
.......
.......
#..#..#", "6"),
(@"..#....
....#..
.#....#
...#...
#....#.
..#....
....#..", "6"),
(@"#.###
.##.#
##.##
.#.#.
.##.#", "5"),
(@"#######
#######
#######
#######
#######
#######
#######", "196")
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
            {
                throw new Exception($"Part 2 test failed: expected '{expected}', got '{result}'");
            }

            Console.WriteLine($"✓ Part 2.{i + 1} test passed");
        }
    }
}
#endif
