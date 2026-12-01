# Day 10: Factory - Solution Explanation

## The Core Insight

This problem is fundamentally about **linear algebra over GF(2)** (the binary field where 1+1=0).

### Why This Matters

1. **Toggle mechanics**: If you press a button twice, it toggles the same lights twice, returning them to their original state. So pressing a button twice = not pressing it at all.

2. **Order doesn't matter**: Pressing button A then B has the same effect as pressing B then A.

3. **Each button: 0 or 1 presses**: You only need to decide whether to press each button (0 or 1 times, never 2+).

## The Mathematical Model

Think of it as a system of equations:

- Each **light** is an equation
- Each **button** is a variable (0 or 1)
- The **target state** is what the equation should equal

For example, if light 0 is toggled by buttons 1, 3, and 5:
```
button[1] XOR button[3] XOR button[5] = target[0]
```

All math is done mod 2 (XOR operations).

## Algorithm Strategy

### Step 1: Build the System

Create a matrix where:
- **Rows** = light positions (equations, one per light)
- **Columns** = buttons (variables)
- **Extra column** = target state (right-hand side of equations)
- **Entry [i,j]** = "does button j toggle light i?" (1 or 0)

### Step 2: Gaussian Elimination (over GF(2))

This is like normal Gaussian elimination, but:
- Addition is XOR (1+1=0, not 2)
- No division needed (we're only using 0s and 1s)
- No multiplication needed (same reason)

The algorithm:
1. **Find a pivot**: Look for a '1' in the current column
2. **Swap rows**: Move that row to the top of the remaining rows
3. **Eliminate**: XOR the pivot row with all other rows that have '1' in this column
4. **Move to next column**

### Step 3: Extract the Solution

After elimination, your matrix will be in "row echelon form":
- Each row has a leading '1' in some column (or is all zeros)
- That leading '1' is the only '1' in its column

The column with the leading '1' corresponds to a button. Look at the target column in that row:
- If target = 1: press that button
- If target = 0: don't press that button

### Step 4: Count

Count how many buttons you need to press (how many '1's in your solution).

## Implementation Tips

For the `countPresses(int target, int[] buttons)` method:

### 1. Bit Manipulation

Use bit operations for efficiency:
- `(target >> bit) & 1` to check if a bit is set
- `state ^= buttons[i]` to apply a button press
- Store each matrix row as a single integer/long (each bit = one column)

### 2. Matrix Representation

Each row is a `long` where:
- Bits 0 to numButtons-1 = the button columns
- Bit numButtons = the target column (augmented)

Example for 3 buttons and target bit:
```
Row format: [target | button2 | button1 | button0]
            bit 3     bit 2    bit 1     bit 0
```

### 3. Gaussian Elimination Row Operations

```csharp
// XOR two rows
row1 ^= row2

// Check if bit is set
(row & (1L << col)) != 0

// Swap rows (use tuple deconstruction)
(matrix[i], matrix[j]) = (matrix[j], matrix[i])
```

### 4. Final Extraction

After elimination, scan each row:
1. Find its leading '1' (leftmost button column with a '1')
2. Check if the target bit is set in that row
3. If yes, that button must be pressed

## Why This Works

The minimum solution comes naturally from Gaussian elimination because:
- It finds **a** solution (not necessarily unique)
- If multiple solutions exist, it tends to find sparse ones (fewer button presses)
- The system is consistent if the puzzle has a solution

## Example Walkthrough

Consider the first test case:
```
[.##.] (3) (1,3) (2) (2,3) (0,2) (0,1)
```

Target: `.##.` = lights 1 and 2 ON, lights 0 and 3 OFF

Buttons (which lights they toggle):
- Button 0: toggles light 3
- Button 1: toggles lights 1, 3
- Button 2: toggles light 2
- Button 3: toggles lights 2, 3
- Button 4: toggles lights 0, 2
- Button 5: toggles lights 0, 1

Matrix setup (rows = lights, cols = buttons):
```
        B5  B4  B3  B2  B1  B0 | Target
Light0: 1   1   0   0   0   0  | 0
Light1: 1   0   0   0   1   0  | 1
Light2: 0   1   1   1   0   0  | 1
Light3: 0   0   1   0   1   1  | 0
```

After Gaussian elimination and back-substitution, we find that pressing buttons 4 and 5 (2 presses total) achieves the target.

## Key Takeaway

This is a classic application of linear algebra to a real-world puzzle. The toggle mechanics map perfectly to XOR operations, and Gaussian elimination gives us an efficient algorithm to find the minimum solution.
