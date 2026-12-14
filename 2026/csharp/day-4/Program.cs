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
        var sum = 0;

        foreach (var line in input.EnumerateLines())
        {
            Console.WriteLine($"---- {line} ----");

            var wildcards = line.Count('?');
            var distinct = line.ToArray().Where(c => c != '?').Distinct().ToArray();
            var specified = line.Length - wildcards;
            var count = 0;

            if (distinct.Length <= 1 || specified <= 1)
            {
                count = 1;
                Console.Write("Just One");
            }
            else
            {
                // from 1 to n length
                //  extend pattern by input char or one of the distinct used chars
                //  check for match
                count = FindMatch(line, line[0] != '?' ? "" + line[0] : "", distinct);

                if (count <= 0) throw new Exception($"Could not find a pattern for {input}");
            }

            Console.WriteLine($"\n {count}");
            sum += count;
        }

        return sum.ToString();
    }

    private static int FindMatch(ReadOnlySpan<char> input, string pattern, char[] available)
    {
        if (input.Length == pattern.Length)
        {
            if (Matches(input, pattern))
            {
                Console.Write($" {pattern.Length}-{pattern}");
                return pattern.Length;
            }
            return -1;
        }

        var nextChar = input[pattern.Length];
        var toTest = nextChar != '?' ? [nextChar] : available;

        var bestSub = int.MaxValue;

        foreach (var c in toTest)
        {
            var nextPattern = pattern + c;

            if (Matches(input, nextPattern))
            {
                Console.Write($" {nextPattern.Length}-{nextPattern}");

                // we don't need to check for other chars - we could only get longer.
                return nextPattern.Length;
            }

            var sub = FindMatch(input, nextPattern, available);

            if (sub > 0)
            {
                bestSub = Math.Min(sub, bestSub);
            }
        }

        return bestSub != int.MaxValue ? bestSub : -1;
    }

    public static string Part2(string input)
    {
        // TODO: Implement part 2
        throw new NotImplementedException();
    }

    private static bool Matches(ReadOnlySpan<char> input, string pattern)
    {
        int i = 0;

        foreach (var c in input)
        {
            var d = pattern[i];

            if (c != '?' && c != d) return false;

            i = (i + 1) % pattern.Length;
        }

        return true;
    }
}



// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    static readonly (string Input, string Expected)[] Part1Examples =
    {
        ("v??v?", "1"),
("??b?????", "1"),
("???", "1"),
("?rv", "2"),
        (@"rgbrgbrgbr", "3"),
("o??v???y", "5"),
("??bg?v??", "4"),
(@"rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???", "16")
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
