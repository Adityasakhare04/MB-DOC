#include "API.h"
#include <stdio.h>
#include <stdlib.h>

#define N 16
#define NORTH 0
#define EAST 1
#define SOUTH 2
#define WEST 3

// Maze data
int horzWall[17][16];   // horizontal walls
int vertWall[16][17];   // vertical walls
int manhattan[N][N];    // floodfill distances

// Robot state
int row = 15, col = 0;  // start at bottom-left (15,0)
int heading = NORTH;
int goToCenter = 1;

// Queue for BFS propagation
typedef struct {
    int r, c;
} Cell;

Cell queue[512];
int qStart = 0, qEnd = 0;

void enqueue(int r, int c) {
    queue[qEnd].r = r;
    queue[qEnd].c = c;
    qEnd = (qEnd + 1) % 512;
}

Cell dequeue() {
    Cell tmp = queue[qStart];
    qStart = (qStart + 1) % 512;
    return tmp;
}

int isEmpty() {
    return qStart == qEnd;
}

// ---- WALL FUNCTIONS ----
void setWall(int dir) {
    switch (dir) {
        case NORTH:
            horzWall[row][col] = 1;
            API_setWall(col, 15 - row, 'n');
            break;
        case EAST:
            vertWall[row][col + 1] = 1;
            API_setWall(col, 15 - row, 'e');
            break;
        case SOUTH:
            horzWall[row + 1][col] = 1;
            API_setWall(col, 15 - row, 's');
            break;
        case WEST:
            vertWall[row][col] = 1;
            API_setWall(col, 15 - row, 'w');
            break;
    }
}

void detectWalls() {
    if (API_wallFront()) {
        setWall(heading);
    }
    if (API_wallLeft()) {
        setWall((heading + 3) % 4);
    }
    if (API_wallRight()) {
        setWall((heading + 1) % 4);
    }
}

// ---- FLOODFILL CALCULATION ----
void recalculate() {
    qStart = qEnd = 0;

    // reset all distances
    for (int i = 0; i < N; i++)
        for (int j = 0; j < N; j++)
            manhattan[i][j] = -1;

    if (goToCenter) {
        manhattan[7][7] = 0;
        manhattan[7][8] = 0;
        manhattan[8][7] = 0;
        manhattan[8][8] = 0;
        enqueue(7, 7);
        enqueue(7, 8);
        enqueue(8, 7);
        enqueue(8, 8);
    } else {
        manhattan[15][0] = 0;
        enqueue(15, 0);
    }

    while (!isEmpty()) {
        Cell c = dequeue();
        int r = c.r, cl = c.c;

        int base = manhattan[r][cl];

        // north
        if (r > 0 && !horzWall[r][cl] && manhattan[r - 1][cl] == -1) {
            manhattan[r - 1][cl] = base + 1;
            enqueue(r - 1, cl);
        }
        // east
        if (cl < 15 && !vertWall[r][cl + 1] && manhattan[r][cl + 1] == -1) {
            manhattan[r][cl + 1] = base + 1;
            enqueue(r, cl + 1);
        }
        // south
        if (r < 15 && !horzWall[r + 1][cl] && manhattan[r + 1][cl] == -1) {
            manhattan[r + 1][cl] = base + 1;
            enqueue(r + 1, cl);
        }
        // west
        if (cl > 0 && !vertWall[r][cl] && manhattan[r][cl - 1] == -1) {
            manhattan[r][cl - 1] = base + 1;
            enqueue(r, cl - 1);
        }
    }
}

void displayDistances() {
    for (int r = 0; r < N; r++)
        for (int c = 0; c < N; c++) {
            char s[4];
            sprintf(s, "%d", manhattan[r][c]);
            API_setText(c, 15 - r, s);
        }
}

// ---- MOVEMENT ----
void turnLeft() {
    heading = (heading + 3) % 4;
    API_turnLeft();
}

void turnRight() {
    heading = (heading + 1) % 4;
    API_turnRight();
}

void moveForward() {
    API_moveForward();
    if (heading == NORTH) row--;
    else if (heading == EAST) col++;
    else if (heading == SOUTH) row++;
    else if (heading == WEST) col--;
}

// ---- DECISION ----
void moveToLowestNeighbor() {
    int r = row, c = col;
    int minVal = 9999;
    int nextDir = heading;

    if (r > 0 && !horzWall[r][c] && manhattan[r - 1][c] < minVal) {
        minVal = manhattan[r - 1][c];
        nextDir = NORTH;
    }
    if (c < 15 && !vertWall[r][c + 1] && manhattan[r][c + 1] < minVal) {
        minVal = manhattan[r][c + 1];
        nextDir = EAST;
    }
    if (r < 15 && !horzWall[r + 1][c] && manhattan[r + 1][c] < minVal) {
        minVal = manhattan[r + 1][c];
        nextDir = SOUTH;
    }
    if (c > 0 && !vertWall[r][c] && manhattan[r][c - 1] < minVal) {
        minVal = manhattan[r][c - 1];
        nextDir = WEST;
    }

    // turn to face nextDir
    int diff = (nextDir - heading + 4) % 4;
    if (diff == 1)
        turnRight();
    else if (diff == 3)
        turnLeft();
    else if (diff == 2) {
        turnRight();
        turnRight();
    }

    moveForward();
}

// ---- MAIN FLOODFILL LOOP ----
void floodfill() {
    for (;;) {
        detectWalls();
        recalculate();
        displayDistances();
        moveToLowestNeighbor();

        // Check goal
        if (goToCenter &&
            ((row == 7 && col == 7) || (row == 7 && col == 8) ||
             (row == 8 && col == 7) || (row == 8 && col == 8))) {
            API_log("Reached center!");
            goToCenter = 0;
            recalculate();
        }

        else if (!goToCenter && row == 15 && col == 0) {
            API_log("Returned to start!");
            break;
        }
    }
}

// ---- MAIN ----
int main() {
    API_log("Starting Floodfill Solver...");
    floodfill();
    API_log("Exploration Complete!");
    return 0;
}

