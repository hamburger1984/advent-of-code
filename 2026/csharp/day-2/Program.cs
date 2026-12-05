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
    private static readonly char[] steps = ['r', 'o', 'y', 'g', 'b', 'v'];

    public static string Part1(string input)
    {
        var totalSteps = 0;
        var index = 0;

        foreach (var c in input)
        {
            totalSteps++;
            index = (index + 1) % steps.Length;

            if (!steps.Contains(c))
            {
                Console.WriteLine("Invalid char = " + c);
                break;
            }

            while (steps[index] != c)
            {
                index = (index + 1) % steps.Length;
                totalSteps++;
            }
        }

        return totalSteps.ToString();
    }

    public static string Part2(string input)
    {
        // calculate best steps.
        // for each current position (char), give in descending order the char that travels the most distance + its distance
        // 0: 0 (d=N), N (d=N-1), N-1 (d=N-2), N-2 (d=N-3) .. 1 (d=1)
        // 1: 1 (d=N), 0 (d=N-1), N   (d=N-2), N-1 (d=N-3) .. 2 (d=1)
        // 2: 2 (d=N), 1 (d=N-1), 0   (d=N-2), N   (d=N-3) .. 3 (d=1)

        var commands = input.GroupBy(c => c).ToDictionary(g => steps.IndexOf(g.Key), g => g.Count());
        var totalSteps = 0;
        var currentIndex = 0;

        while (commands.Count > 0)
        {
            if (commands.Remove(currentIndex, out int count))
            {
                Console.Write(count + "×" + steps[currentIndex]);
                totalSteps += count * steps.Length;
                // currentIndex unchanged
                continue;
            }

            for (var i = 1; i < steps.Length; i++)
            {
                var target = (currentIndex + steps.Length - i) % steps.Length;

                if (commands.TryGetValue(target, out var value))
                {
                    totalSteps += steps.Length - i;
                    currentIndex = target;
                    Console.Write(steps[currentIndex]);
                    value--;
                    if (value == 0) commands.Remove(target);
                    else commands[target] = value;
                    break;
                }
            }
        }
        Console.WriteLine();

        return totalSteps.ToString();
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
        string[] input = ["roygbv", "vbgyor", "vvvvvv"];
        string[] expected = ["11", "30", "35"];

        for (var i = 0; i < 3; i++)
        {
            var result = Solution.Part1(input[i]);
            if (result != expected[i])
                throw new Exception($"Part 1 test failed: expected '{expected[i]}', got '{result}'");
        }

        Console.WriteLine("✓ Part 1 test passed");
    }

    static void TestPart2()
    {
        string[] input = ["rybryb", "rvvvbg", "groovyyoyo", "roygbvroygbvroygbv"];
        string[] expected = ["32", "33", "55", "103"];

        for (var i = 0; i < 4; i++)
        {
            var result = Solution.Part2(input[i]);
            if (result != expected[i])
                throw new Exception($"Part 2 test failed: expected '{expected[i]}', got '{result}'");
        }

        Console.WriteLine("✓ Part 2 test passed");
    }
}
#endif
