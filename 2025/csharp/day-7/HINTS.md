# Day 7: Laboratories - Solution Strategy

## Problem Summary

**Part 1**: Count how many times a tachyon beam is split as it moves down through a grid with splitters (`^`).
- ✅ **Solved** - Answer: 1656

**Part 2**: Count the number of different timelines (paths) when using quantum tachyon splitting (particle takes BOTH left and right at each splitter).

## Part 2: The Issue with Your Current Code

Looking at your Part 2 implementation, there's a **critical bug**:

```csharp
var lasers = new HashSet<int>();  // ❌ This variable is never initialized!
```

The variable `lasers` is referenced but never created in Part 2, which will cause a compilation error.

## Conceptual Difference Between Part 1 and Part 2

### Part 1 (Classical Physics)
- A beam hits a splitter and **stops**
- Two **new** beams continue left and right
- Count: Total number of splits

### Part 2 (Quantum Many-Worlds)
- A **single particle** takes **both** paths simultaneously
- Each split creates a new **timeline/universe**
- Count: Total number of distinct final timelines

## Strategy for Part 2

Think of this as a **graph traversal problem**:

1. **Model as a Tree/DAG**:
   - Start with 1 particle at position S
   - Each splitter creates a branch point
   - Track all unique paths the particle can take

2. **Key Insight**: 
   - The answer is the number of **leaf nodes** (exit points) in your path tree
   - OR the number of **unique complete paths** from S to the bottom

3. **Approach Options**:

   **Option A: Path Counting (Recursive)**
   - For each position, count paths that reach the bottom
   - When you hit a splitter: `paths(left) + paths(right)`
   - Memoize to avoid recalculating the same position
   
   **Option B: BFS/DFS State Tracking**
   - Track `(row, column, path_history)` as state
   - Use a Set to count unique complete paths
   - A path is complete when it reaches the bottom row

   **Option C: Dynamic Programming**
   - Build from bottom-up
   - For each cell: "how many ways can I reach the bottom?"
   - For splitters: sum the ways from left + right positions

## Important Considerations

### What Defines a Unique Timeline?

Re-read the problem carefully. The examples show:
- "Timeline where particle always went left"
- "Timeline where particle alternated"
- "Timeline where particle ends up at same point but different path"

This suggests timelines are differentiated by the **sequence of decisions** made, not just the final position.

### Recommended Data Structure

```csharp
// Track: (row, col, decision_sequence)
record State(int Row, int Col, string Decisions);
```

OR simpler (if position doesn't matter for uniqueness):

```csharp
// Just track the sequence of L/R decisions as a string or bitmask
HashSet<string> uniquePaths = new();
```

### Algorithm Sketch

```
1. Parse grid, find S position
2. Use DFS/BFS starting from S
3. For each position:
   - If empty (.), continue straight down
   - If splitter (^):
     * Fork into TWO paths (left and right)
     * Continue both independently
4. When reaching bottom row, record the path
5. Count unique paths
```

## Debugging Tips

1. **Test with the example** - should get exactly 40 timelines
2. **Trace manually** for the first few rows to understand the branching
3. **Check if you're double-counting** paths that converge and diverge again
4. **Visualize**: Print out which paths you're finding

## Common Pitfalls

- ❌ Thinking paths that meet are the same timeline (they're not - different histories!)
- ❌ Not handling the case where both branches go to the same cell
- ❌ Confusing "number of splits" with "number of timelines"
- ❌ Forgetting that empty cells (`.`) also continue the path downward

## Expected Answer

The example shows 40 different timelines. Your actual input will be larger, but the same principles apply.

Good luck! The key is understanding that each distinct **sequence of choices** at splitters creates a unique timeline, even if they end at the same position.
