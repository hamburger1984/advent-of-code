# Day 12: Christmas Tree Farm - Solution Strategy

## Problem Summary

**Part 1**: Determine which regions can fit all required presents (2D polyomino packing).
- ✅ **Solved** - Answer: 479

**Part 2**: Not available yet (requires solving more stars first).

## Review of Your Part 1 Solution

Your implementation is **sophisticated and well-structured**! Let's review what you've done:

### Strengths ✅

1. **Shape Preprocessing**: You generate all unique orientations (rotations + flips) upfront
2. **Backtracking with Pruning**: Classic constraint satisfaction approach
3. **Early Exit Optimization**: Check if remaining shapes can possibly fit
4. **Grid State Management**: Clean place/remove operations

### Your Implementation is Already Very Good!

The code structure shows:
- Proper separation of concerns (Grid, Shape, ShapeOrientation)
- Efficient collision detection
- Smart pruning (total cells check, remaining cells check)
- Largest-first heuristic for shape ordering

## If You're Having Issues...

### Potential Issues to Check

1. **Shape Normalization**: Are rotations/flips generating correct unique orientations?
   - Debug by printing orientations for each shape
   - Verify orientation count matches expected (max 8, could be fewer with symmetry)

2. **Grid Bounds**: Off-by-one errors in placement checking
   - Check: `x <= grid.Width - orientation.Width` (should this be `<`?)
   - Verify placement doesn't go out of bounds

3. **Shape Cell Extraction from Bitmask**:
   ```csharp
   // You're using: (shape & (1 << (8 - bitPosition)))
   // Verify this matches the input format!
   ```
   The 3×3 grid should be:
   ```
   Position: 0 1 2
             3 4 5
             6 7 8
   ```
   
4. **Rotation Logic**: 
   - Your `Rotate90` is `(x,y) → (-y, x)` then normalize
   - Verify this produces correct 90° clockwise rotation

### Debug Strategy

Add debug output to verify shape parsing:

```csharp
#if DEBUG
Console.WriteLine($"Shape {i}:");
Console.WriteLine($"  Cells: {string.Join(", ", cells.Select(c => $"({c.x},{c.y})"))}");
Console.WriteLine($"  Orientations: {orientations.Length}");
foreach (var o in orientations) {
    Console.WriteLine($"    {o.Width}×{o.Height}: {string.Join(",", o.Cells.Select(c => $"({c.x},{c.y})"))}");
}
#endif
```

### Test with Example

Manually verify the first region `4×4: 0 0 0 0 2 0`:
- Two copies of shape 4: `###`, `#..`, `###`
- Should be solvable
- Your code shows it's solvable in the example

## Common Polyomino Packing Pitfalls

### 1. Shape Parsing
Make sure the 3×3 grid is read correctly:
```
###
#..
###
```
Should become cells: `[(0,0),(1,0),(2,0),(0,1),(0,2),(1,2),(2,2)]`

### 2. Duplicate Orientations
Symmetrical shapes have fewer unique orientations:
```
###
.#.  ← This has rotational symmetry
###
```
Only 4 unique orientations (not 8).

Your `HashSet<string>` deduplication should handle this.

### 3. Backtracking Order
You're sorting by largest shapes first - good heuristic!

Alternative: Try sorting by "most constrained" (fewest possible placements).

### 4. Timeout on Large Inputs
If Part 1 is too slow:
- Add more aggressive pruning
- Use dancing links (DLX) algorithm
- Cache impossible configurations

## Optimization Ideas

### 1. Memoization
Cache unsolvable states:
```csharp
var impossibleStates = new HashSet<string>();

string GetStateKey(Grid grid, List<int> remainingShapes) {
    // Serialize grid + remaining shapes
}

if (impossibleStates.Contains(stateKey))
    return false;
```

### 2. Better Placement Order
Instead of trying every (x, y), find the first empty cell and try shapes there:
```csharp
// Find top-left empty cell
(int x, int y) FindFirstEmpty(Grid grid) {
    for (int y = 0; y < grid.Height; y++)
        for (int x = 0; x < grid.Width; x++)
            if (!grid.occupied[y,x])
                return (x, y);
    return (-1, -1);
}
```

This reduces branching factor significantly!

### 3. Constraint Propagation
After placing a shape, check if any remaining shape can still fit anywhere.

## Part 2 Expectations

Part 2 is not available yet (needs 6 more stars). When it becomes available, expect:
- A variation on the packing constraint
- Possibly: shapes can overlap in certain ways
- Possibly: different scoring metric
- Possibly: infinite grid / find minimal bounding box

## Final Thoughts

Your current solution is **well-implemented**. If it's not producing the right answer:

1. **Test with the example** - does it return 2?
2. **Debug shape parsing** - print out the shapes and orientations
3. **Verify the backtracking** - add debug prints showing placement attempts
4. **Check grid state** - ensure place/remove are exact inverses

The algorithm is sound. If there's a bug, it's likely in:
- Shape parsing from the 3×3 grid representation
- Coordinate system inconsistency
- Off-by-one error in bounds checking

Good luck! Your code structure is excellent - debugging should reveal any issues quickly.
