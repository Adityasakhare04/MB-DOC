from collections import deque

# 0 = free path, 1 = wall
maze = [
    [0, 1, 0, 0, 0, 0],
    [0, 1, 0, 1, 1, 0],
    [0, 0, 0, 1, 0, 0],
    [1, 1, 0, 1, 0, 1],
    [0, 0, 0, 0, 0, 0]
]

rows, cols = len(maze), len(maze[0])
start = (0, 0)
goal = (4, 5)

# Directions: Up, Down, Left, Right
dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]

def flood_fill(maze, start, goal):
    q = deque([start])
    dist = [[-1]*cols for _ in range(rows)]
    dist[start[0]][start[1]] = 0

    while q:
        r, c = q.popleft()

        for dr, dc in dirs:
            nr, nc = r + dr, c + dc
            if 0 <= nr < rows and 0 <= nc < cols and maze[nr][nc] == 0 and dist[nr][nc] == -1:
                dist[nr][nc] = dist[r][c] + 1
                q.append((nr, nc))

    return dist

def get_path(dist, start, goal):
    if dist[goal[0]][goal[1]] == -1:
        return None  # No path

    path = [goal]
    r, c = goal
    while (r, c) != start:
        for dr, dc in dirs:
            nr, nc = r + dr, c + dc
            if 0 <= nr < rows and 0 <= nc < cols and dist[nr][nc] == dist[r][c] - 1:
                path.append((nr, nc))
                r, c = nr, nc
                break
    path.reverse()
    return path

dist = flood_fill(maze, start, goal)
path = get_path(dist, start, goal)

# Print distance map
print("Flood Fill Distance Map:")
for row in dist:
    print(row)

# Print path
print("\nShortest Path:", path)

