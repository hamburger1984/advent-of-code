# Day 11: Reactor - Solution Strategy

## Problem Summary

Find all paths from device "you" to device "out" in a directed graph.

## Problem Recognition

This is a **graph path counting** problem - specifically counting all simple paths between two nodes.

## Your Current Status

You have:
- Example input showing device connections
- Expected answer: 5 paths
- Template code ready to implement

## Understanding the Input

```
aaa: you hhh        // aaa connects to: you, hhh
you: bbb ccc        // you connects to: bbb, ccc
bbb: ddd eee        // bbb connects to: ddd, eee
...
```

This defines a **directed graph**:
- **Nodes**: device names
- **Edges**: directed connections (one-way only)

## Solution Strategy

### Step 1: Build the Graph

Parse input into an adjacency list:

```csharp
// Dictionary mapping device -> list of connected devices
var graph = new Dictionary<string, List<string>>();

foreach (var line in input.Split('\n'))
{
    var parts = line.Split(':');
    var device = parts[0].Trim();
    var connections = parts[1].Trim()
                              .Split(' ', StringSplitOptions.RemoveEmptyEntries);
    
    graph[device] = new List<string>(connections);
}
```

### Step 2: Count All Paths from "you" to "out"

Use **Depth-First Search (DFS)** with path tracking:

```csharp
int CountPaths(string current, string target, 
               Dictionary<string, List<string>> graph,
               HashSet<string> visited)
{
    // Base case: reached target
    if (current == target)
        return 1;
    
    // Base case: no outgoing edges
    if (!graph.ContainsKey(current))
        return 0;
    
    // Mark current node as visited (prevent cycles)
    visited.Add(current);
    
    int pathCount = 0;
    foreach (var next in graph[current])
    {
        // Only visit if not already in current path
        if (!visited.Contains(next))
        {
            pathCount += CountPaths(next, target, graph, visited);
        }
    }
    
    // Backtrack: remove from visited
    visited.Remove(current);
    
    return pathCount;
}
```

### Step 3: Call with Start and End

```csharp
var visited = new HashSet<string>();
var count = CountPaths("you", "out", graph, visited);
return count.ToString();
```

## Why DFS with Backtracking?

### The visited Set Prevents Cycles
Without it, you could loop forever in cycles like:
```
A -> B -> C -> A -> B -> ...
```

### Backtracking Allows Multiple Paths Through Same Node
Consider:
```
you -> A -> out
you -> B -> A -> out
```

Node A is visited in **both paths**, but they're different paths!

The backtracking (`visited.Remove(current)`) allows this.

## Alternative: BFS with Path Tracking

```csharp
var queue = new Queue<(string node, HashSet<string> path)>();
queue.Enqueue(("you", new HashSet<string>{"you"}));

int pathCount = 0;

while (queue.Count > 0)
{
    var (current, path) = queue.Dequeue();
    
    if (current == "out")
    {
        pathCount++;
        continue;
    }
    
    if (!graph.ContainsKey(current))
        continue;
    
    foreach (var next in graph[current])
    {
        if (!path.Contains(next))
        {
            var newPath = new HashSet<string>(path);
            newPath.Add(next);
            queue.Enqueue((next, newPath));
        }
    }
}

return pathCount;
```

## Performance Considerations

### Cycle Detection is Critical
Without visited tracking, you'll infinite loop or stack overflow!

### Path Length
In the example, paths are short (3-4 hops). Real input might be larger, but likely still manageable with DFS.

### Memoization (Optional)
If you see repeated subproblems:
```csharp
var memo = new Dictionary<string, int>();

int CountPaths(string current, ...)
{
    if (memo.ContainsKey(current))
        return memo[current];
    
    // ... compute count ...
    
    memo[current] = count;
    return count;
}
```

**BUT CAREFUL**: Memoization only works if the answer for a node doesn't depend on the current path (which it does here due to cycle prevention).

## Trace Through Example

Let's manually trace the example:

```
you -> bbb -> ddd -> ggg -> out  ✓
you -> bbb -> eee -> out         ✓
you -> ccc -> ddd -> ggg -> out  ✓
you -> ccc -> eee -> out         ✓
you -> ccc -> fff -> out         ✓
```

Total: 5 paths ✓

## Implementation Template

```csharp
public static string Part1(string input)
{
    // Build graph
    var graph = new Dictionary<string, List<string>>();
    
    foreach (var line in input.Split('\n'))
    {
        var parts = line.Split(':');
        var device = parts[0].Trim();
        var outputs = parts[1].Trim()
                              .Split(' ', StringSplitOptions.RemoveEmptyEntries)
                              .ToList();
        graph[device] = outputs;
    }
    
    // Count paths using DFS
    var visited = new HashSet<string>();
    int count = CountPaths("you", "out", graph, visited);
    
    return count.ToString();
}

private static int CountPaths(string current, string target,
                              Dictionary<string, List<string>> graph,
                              HashSet<string> visited)
{
    if (current == target)
        return 1;
    
    if (!graph.ContainsKey(current))
        return 0;
    
    visited.Add(current);
    
    int totalPaths = 0;
    foreach (var next in graph[current])
    {
        if (!visited.Contains(next))
        {
            totalPaths += CountPaths(next, target, graph, visited);
        }
    }
    
    visited.Remove(current);
    return totalPaths;
}
```

## Common Pitfalls

- ❌ Forgetting to backtrack (`visited.Remove(current)`)
- ❌ Not handling devices with no outgoing connections
- ❌ Infinite loops from cycles
- ❌ Parsing errors (whitespace, empty outputs)

## Testing

Make sure your code produces exactly **5** for the example input!

This is a straightforward graph problem - once you have the graph structure, the path counting is a classic DFS algorithm. Good luck!
