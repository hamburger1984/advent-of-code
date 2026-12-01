# Day 9: Movie Theater - Solution Strategy

## Problem Summary

**Part 1**: Find the largest rectangle with red tiles at two opposite corners.
- ✅ **Solved** - Answer: 4758121828

**Part 2**: Find the largest rectangle with red tiles at opposite corners, but the rectangle can only include red or green tiles. Green tiles form a connected loop through all red tiles, and fill the interior of that loop.

## Understanding Part 2: The Green Tiles

### Key Constraint
"Every red tile is connected to the red tile before and after it by a straight line of green tiles."

This means:
- Red tiles form a **polygon** when connected in list order
- The connections between consecutive red tiles are filled with green tiles
- The **interior** of this polygon is also filled with green tiles

### What You're Doing Now

Your current code generates an SVG to visualize the shape - good debugging approach! But you're returning a hardcoded "24" instead of calculating the answer.

## Strategy for Part 2

### Step 1: Build the Polygon of Red and Green Tiles

1. **Create the perimeter**:
   - For each consecutive pair of red tiles in the list
   - Add all tiles on the straight line between them (these are green)
   - Don't forget to connect the last red tile back to the first!

2. **Fill the interior**:
   - Use a flood-fill or ray-casting algorithm
   - All tiles **inside** the polygon formed by red tiles are green
   - Classic "point in polygon" problem

### Step 2: Find Valid Rectangles

For each pair of red tiles (as opposite corners):
1. Calculate the rectangle bounds
2. Check if **all** tiles in that rectangle are either red or green
3. Track the maximum area found

## Algorithm: Determine Interior Tiles

### Option A: Scanline Fill
```
For each row y:
  Find where the polygon boundary crosses this row
  All tiles between crossings are interior
```

### Option B: Ray Casting
```
For each tile (x, y):
  Cast a ray to the right
  Count how many polygon edges it crosses
  Odd count = inside, Even count = outside
```

### Option C: Shoelace + Pick's Theorem
```
1. Use shoelace formula to find polygon area
2. Use Pick's theorem to find interior points
3. Combine with perimeter points
```

## Recommended Approach

**Scanline with Edge List**:

1. **Build edge list** from consecutive red tile pairs
2. **For each potential rectangle**:
   - Get the bounding box from two red corners
   - Check if all cells in that box are green or red
   - Use your pre-computed green tile set for fast lookup

3. **Pre-compute green tiles**:
   ```csharp
   var greenTiles = new HashSet<(int x, int y)>();
   
   // Add perimeter green tiles
   for (int i = 0; i < redTiles.Count; i++) {
       var start = redTiles[i];
       var end = redTiles[(i + 1) % redTiles.Count];
       // Add all tiles on line from start to end
   }
   
   // Add interior green tiles
   // (Use flood fill or scanline)
   ```

## Implementation Tips

### 1. Line Interpolation
To fill green tiles between red tiles:
```csharp
// If horizontal line (same y)
if (start.y == end.y) {
    for (int x = Math.Min(start.x, end.x); 
         x <= Math.Max(start.x, end.x); x++) {
        greenTiles.Add((x, start.y));
    }
}
// If vertical line (same x)
else if (start.x == end.x) {
    for (int y = Math.Min(start.y, end.y); 
         y <= Math.Max(start.y, end.y); y++) {
        greenTiles.Add((start.x, y));
    }
}
```

### 2. Interior Fill (Flood Fill)
```csharp
// Find a point definitely inside the polygon
// (e.g., centroid of red tiles, or any point you verify)
var interior = FindInteriorPoint(redTiles);

// Flood fill from that point
FloodFill(interior, greenTiles, redTiles);
```

### 3. Optimization
For large grids, instead of checking every pair of red tiles:
- Sort red tiles by x, then y
- Only check pairs where one tile is upper-left of the other
- Early exit if rectangle would be smaller than current max

## Validation with Example

The example shows:
- 8 red tiles forming a polygon
- Largest valid rectangle: area 24

Trace through manually:
1. Build the green tile set (perimeter + interior)
2. For each pair of red tiles, check if the rectangle is valid
3. The example shows the rectangle between (2,3) and (9,5)

## Common Pitfalls

- ❌ Forgetting to wrap the last red tile to the first
- ❌ Not filling the interior, only the perimeter
- ❌ Assuming all tiles are valid (ignoring the red/green constraint)
- ❌ Off-by-one errors in rectangle bounds

## Debugging Steps

1. ✅ Your SVG visualization is excellent - keep that!
2. Print the count of green tiles - should match the example's X marks
3. For the example, manually verify which rectangles are valid
4. Check that your flood fill correctly identifies interior tiles

The key insight is: **pre-compute all green tiles once**, then checking rectangles becomes a simple lookup operation.
