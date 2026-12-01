# Day 10: Factory - Solution Strategy

## Problem Summary

Configure indicator lights by pressing buttons. Each button toggles specific lights. Find the minimum number of button presses needed for all machines.

## Problem Recognition

This is a **classic problem** in computer science and mathematics!

You have:
- A target state (bit pattern of lights)
- Buttons that flip specific bits
- Goal: Find minimum number of button presses

This is called **"Lights Out"** or **"Gaussian Elimination over GF(2)"** (binary field).

## Why This is a Linear Algebra Problem

### Key Insight

Since pressing a button twice = doing nothing (toggle twice returns to original state), you only care about pressing each button **0 or 1 times** (modulo 2).

This becomes a **system of linear equations** over the binary field GF(2):
- Each button is a variable (pressed or not pressed)
- Each light is an equation
- Solve for which buttons to press

## Your Current Implementation

You've correctly identified:
- Converting target to a bitmask ✓
- Converting buttons to bitmasks ✓
- Need to solve for minimum presses ✓

But you stopped at `throw new NotImplementedException()` in the `countPresses` function.

## Solution Strategy

### Approach 1: Gaussian Elimination (Recommended)

Build a matrix where:
- **Rows** = indicator lights (bits)
- **Columns** = buttons
- **Matrix[i][j]** = 1 if button j toggles light i, else 0
- **Target vector** = desired state of each light

Then solve: **A × x = b** (mod 2)
- A = matrix of button effects
- x = which buttons to press
- b = target state

```csharp
// Build augmented matrix
bool[,] matrix = new bool[numBits, numButtons + 1];

// Fill matrix
for (int bit = 0; bit < numBits; bit++) {
    for (int btn = 0; btn < numButtons; btn++) {
        matrix[bit, btn] = (buttons[btn] & (1 << bit)) != 0;
    }
    // Target column
    matrix[bit, numButtons] = (target & (1 << bit)) != 0;
}

// Gaussian elimination over GF(2)
// ... row reduction ...

// Count 1s in solution vector
```

### Approach 2: Brute Force with Pruning

For small numbers of buttons (<20):
```csharp
// Try all 2^n combinations
int minPresses = int.MaxValue;

for (int mask = 0; mask < (1 << numButtons); mask++) {
    int state = 0;
    int presses = 0;
    
    for (int btn = 0; btn < numButtons; btn++) {
        if ((mask & (1 << btn)) != 0) {
            state ^= buttons[btn];
            presses++;
        }
    }
    
    if (state == target) {
        minPresses = Math.Min(minPresses, presses);
    }
}

return minPresses;
```

This works if button count is small (which it likely is for AoC).

### Approach 3: BFS/DFS State Search

Treat as graph search:
- State = current light configuration
- Actions = press each button
- Goal = target configuration
- Use BFS to find shortest path

## Recommended Implementation

**For AoC constraints**, the brute force approach is likely sufficient:

```csharp
private static long countPresses(int target, int[] buttons)
{
    int numButtons = buttons.Length;
    
    // Try all combinations of button presses
    int minPresses = int.MaxValue;
    int combinations = 1 << numButtons;
    
    for (int mask = 0; mask < combinations; mask++)
    {
        int state = 0;
        int presses = BitOperations.PopCount((uint)mask); // count 1-bits
        
        // Apply each button if its bit is set
        for (int i = 0; i < numButtons; i++)
        {
            if ((mask & (1 << i)) != 0)
            {
                state ^= buttons[i]; // XOR toggles the bits
            }
        }
        
        if (state == target)
        {
            minPresses = Math.Min(minPresses, presses);
        }
    }
    
    return minPresses == int.MaxValue ? 0 : minPresses;
}
```

## Optimization: Gaussian Elimination

If brute force is too slow, implement proper Gaussian elimination:

```csharp
private static long countPresses(int target, int[] buttons)
{
    int numBits = 32 - int.LeadingZeroCount(
        Math.Max(target, buttons.Max()));
    int numButtons = buttons.Length;
    
    // Create augmented matrix [A | b]
    var matrix = new bool[numBits, numButtons + 1];
    
    // Fill matrix
    for (int bit = 0; bit < numBits; bit++)
    {
        for (int btn = 0; btn < numButtons; btn++)
        {
            matrix[bit, btn] = ((buttons[btn] >> bit) & 1) == 1;
        }
        matrix[bit, numButtons] = ((target >> bit) & 1) == 1;
    }
    
    // Row reduction (Gaussian elimination in GF(2))
    int[] solution = GaussianEliminationGF2(matrix, numBits, numButtons);
    
    if (solution == null)
        return 0; // No solution exists
    
    // Count button presses
    return solution.Count(x => x == 1);
}
```

## Test with Examples

From the problem:
1. `[.##.]` (target=0110 binary) with given buttons → answer: 2
2. Second machine → answer: 3
3. Third machine → answer: 2

Total: 7

Test your implementation on these first!

## Common Pitfalls

- ❌ Trying to count button presses > 1 (you only need 0 or 1)
- ❌ Not handling the XOR correctly
- ❌ Forgetting that pressing a button twice cancels out
- ❌ Off-by-one errors in bit indexing

## Expected Behavior

- Brute force: ~O(2^n × n) where n = number of buttons
- For n ≤ 20, this is totally fine (~10^7 operations)
- For n > 20, use Gaussian elimination (~O(n^3))

Start with brute force, optimize only if needed!
