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
        var most_common = input.Split('\n').Where(l => !string.IsNullOrWhiteSpace(l))
            .CountBy(l => l).OrderByDescending(p => p.Value).Take(3).Select(p => int.Parse(p.Key)).ToArray();
        var result = most_common.Aggregate(1, (x, y) => x * y);
        return result.ToString();
    }

    public static string Part2(string input)
    {
        var least_common = input.Split('\n').Where(l => !string.IsNullOrWhiteSpace(l))
            .CountBy(l => l).OrderBy(p => p.Value).Take(3).Select(p => int.Parse(p.Key)).ToArray();
        var result = least_common.Aggregate(1, (x, y) => x * y);
        return result.ToString();
    }
}

// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    public static void RunTests()
    {
        TestPart1();
        TestPart2();
        Console.WriteLine("All tests passed!");
    }

    static void TestPart1()
    {
        const string input = @"57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
";
        const string expected = "186276";

        var result = Solution.Part1(input);
        if (result != expected)
            throw new Exception($"Part 1 test failed: expected '{expected}', got '{result}'");

        Console.WriteLine("✓ Part 1 test passed");
    }

    static void TestPart2()
    {
        const string input = @"57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
";
        const string expected = "193050";

        var result = Solution.Part2(input);
        if (result != expected)
            throw new Exception($"Part 2 test failed: expected '{expected}', got '{result}'");

        Console.WriteLine("✓ Part 2 test passed");
    }
}
#endif
