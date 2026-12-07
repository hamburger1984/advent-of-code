#if DEBUG
// Run tests first in debug mode
Tests.RunTests();
Console.WriteLine();
#endif

var input = File.ReadAllText("input.txt").TrimEnd();

Console.WriteLine($"Part 1: {Solution.Part1(input)}");
Console.WriteLine($"Part 2: {Solution.Part2(input)}");

static class Solution
{
    public static string Part1(string input)
    {
        // TODO: Implement part 1
        throw new NotImplementedException();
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

(@"", "2"),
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
