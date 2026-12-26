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
        Console.WriteLine(input);

        var ops = Ops(input).ToArray();

        var values = new List<int>();

        foreach (var c in AllCombinations(ops.Length, 3))
        {
            if (!ops[c[0]].CanStart()) continue;

            var s = new ScreenState();

            foreach (var o in c)
            {
                var op = ops[o];
                op.Apply(s);
                Console.Write(op + ":" + s + " ");
            }

            Console.Write("\n");
            values.Add(s.Value);
        }

        Console.WriteLine(string.Join(", ", values.Distinct().Order()));

        return values.Distinct().Sum().ToString();
    }

    public static string Part2(string input)
    {
        // TODO: Implement part 2
        throw new NotImplementedException();
    }

    private static IEnumerable<int[]> AllCombinations(int max, int len)
    {
        var result = new int[len];

        for (var i = 0; i < max; i++)
        {
            result[0] = i;
            foreach (var c in InnerCombinations(result, max, 1, len))
                yield return c;
        }
    }

    private static IEnumerable<int[]> InnerCombinations(int[] result, int max, int v, int len)
    {
        yield return result.Take(v).ToArray();

        if (v == result.Length) { yield break; }

        for (var i = 0; i < max; i++)
        {
            result[v] = i;
            foreach (var c in InnerCombinations(result, max, v + 1, len))
                yield return c;
        }
    }

    private class ScreenState
    {
        public ScreenState()
        {
        }

        public int Value { get; set; } = 0;

        public override string ToString()
        {
            return Value.ToString();
        }
    }

    private interface IAction
    {
        void Apply(ScreenState state);
        bool CanStart();
    }

    private class Digit : IAction
    {
        public Digit(char digit)
        {
            Value = digit;
        }

        public char Value { get; init; }

        public void Apply(ScreenState state)
        {
            if (state.Value == 0)
                state.Value = Value - '0';
            else
                state.Value = state.Value * 10 + (Value - '0');
        }

        public bool CanStart()
        {
            return true;
        }

        public override string ToString()
        {
            return "=" + Value;
        }
    }

    private class Mul : IAction
    {
        public Mul(int number)
        {
            Value = number;
        }

        public int Value { get; init; }

        public void Apply(ScreenState state)
        {
            state.Value *= Value;
        }

        public bool CanStart()
        {
            return false;
        }

        public override string ToString()
        {
            return "x" + Value.ToString();
        }
    }

    private class Div : IAction
    {
        public Div(int number)
        {
            Value = number;
        }

        public int Value { get; init; }

        public void Apply(ScreenState state)
        {
            state.Value = (int)MathF.Floor(state.Value / Value);
        }

        public bool CanStart()
        {
            return false;
        }

        public override string ToString()
        {
            return "/" + Value.ToString();
        }
    }

    private class Subst : IAction
    {
        public Subst(char a, char b)
        {
            A = a;
            B = b;
        }
        public char A { get; init; }
        public char B { get; init; }
        public void Apply(ScreenState state)
        {
            var s = state.Value.ToString();
            state.Value = int.Parse(s.Replace(A, B));
        }

        public bool CanStart()
        {
            return A == '0';
        }

        public override string ToString()
        {
            return A + "->" + B;
        }
    }

    private class Oct : IAction
    {
        public void Apply(ScreenState state)
        {
            state.Value = int.Parse(Convert.ToString(state.Value, 8));
        }

        public bool CanStart()
        {
            return false;
        }

        public override string ToString()
        {
            return "Oc";
        }
    }

    private class Bksp : IAction
    {
        public void Apply(ScreenState state)
        {
            state.Value = state.Value / 10;
        }

        public bool CanStart()
        {
            return false;
        }

        public override string ToString()
        {
            return "<<";
        }
    }

    private static IEnumerable<IAction> Ops(string input) => input.Split([' ', '[', ']'], StringSplitOptions.RemoveEmptyEntries)
            .Select<string, IAction>(s =>
            {
                if (s.StartsWith('*'))
                    return new Mul(int.Parse(s[1..]));
                if (s.StartsWith('/'))
                    return new Div(int.Parse(s[1..]));
                if (s == "bksp")
                    return new Bksp();
                if (s == "oct")
                    return new Oct();
                if (s.Contains("->"))
                {
                    var parts = s.Split("->");
                    return new Subst(parts[0][0], parts[1][0]);
                }
                return new Digit(s[0]);
            });

}

// Test examples - auto-generated from task description
#if DEBUG
static class Tests
{
    static readonly (string Input, string Expected)[] Part1Examples =
    {
        ("[9] [*9] [/2] [1->9] [oct] [bksp]", "4268")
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
                throw new Exception($"Part 2.{i + 1} test failed: expected '{expected}', got '{result}'");

            Console.WriteLine($"✓ Part 2.{i + 1} test passed");
        }
    }
}
#endif
