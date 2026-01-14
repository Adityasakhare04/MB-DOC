#include "solver.h"
#include "API.h"
#include <stdlib.h>
#include <stdio.h>

// --------------------------------------
// Global Variables
// --------------------------------------
int initialized = 0;
int goToCenter = 1;

int horzWall[17][16];
int vertWall[16][17];
int Manhattans[16][16];

int queueStart = 0;
int queueEnd = 0;
struct Cell* queue[512];

struct Cell* currPos;
int currHead;

// --------------------------------------
// Basic Struct & Queue Functions
// --------------------------------------
struct Cell* newCell(int r, int c) {
    struct Cell* p = malloc(sizeof(struct Cell));
    p->row = r;
    p->col = c;
    return p;
}

void insertQueue(struct Cell* input) {
    queue[queueEnd] = input;
    queueEnd = (queueEnd + 1) % 512;
}

void popQueueFront() {
    free(queueFront());
    queueStart = (queueStart + 1) % 512;
}

struct Cell* queueFront() {
    return queue[queueStart];
}

// --------------------------------------
// Initialization
// --------------------------------------
void initElements() {
    currPos = newCell(15, 0);
    currHead = NORTH;

    for (int i = 0; i < 17; i++)
        for (int j = 0; j < 16; j++)
            horzWall[i][j] = 0;

    for (int i = 0; i < 16; i++)
        for (int j = 0; j < 17; j++)
            vertWall[i][j] = 0;

    queueStart = 0;
    queueEnd = 0;
}

// --------------------------------------
// Debug Helper
// --------------------------------------
void debug_log(const char* msg) {
    fprintf(stderr, "%s\n", msg);
}

// --------------------------------------
// Display Manhattan values in simulator
// --------------------------------------
void displayManhatttans() {
    for (int row = 0; row < 16; row++)
        for (int col = 0; col < 16; col++) {
            char str[4];
            sprintf(str, "%d", Manhattans[row][col]);
            API_setText(col, 15 - row, str);
        }
}

// --------------------------------------
// Wall Mapping
// --------------------------------------
void setWall(int dir) {
    int currX = currPos->col;
    int currY = 15 - currPos->row;

    switch (dir) {
        case NORTH:
            horzWall[currPos->row][currPos->col] = 1;
            API_setWall(currX, currY, 'n');
            break;
        case EAST:
            vertWall[currPos->row][currPos->col + 1] = 1;
            API_setWall(currX, currY, 'e');
            break;
        case SOUTH:
            horzWall[currPos->row + 1][currPos->col] = 1;
            API_setWall(currX, currY, 's');
            break;
        case WEST:
            vertWall[currPos->row][currPos->col] = 1;
            API_setWall(currX, currY, 'w');
            break;
    }
}

// --------------------------------------
// Sensor-based Wall Detection
// --------------------------------------
void detectWalls() {
    switch (currHead) {
        case NORTH:
            if (API_wallFront()) setWall(NORTH);
            if (API_wallLeft())  setWall(WEST);
            if (API_wallRight()) setWall(EAST);
            break;
        case EAST:
            if (API_wallFront()) setWall(EAST);
            if (API_wallLeft())  setWall(NORTH);
            if (API_wallRight()) setWall(SOUTH);
            break;
        case SOUTH:
            if (API_wallFront()) setWall(SOUTH);
            if (API_wallLeft())  setWall(EAST);
            if (API_wallRight()) setWall(WEST);
            break;
        case WEST:
            if (API_wallFront()) setWall(WEST);
            if (API_wallLeft())  setWall(SOUTH);
            if (API_wallRight()) setWall(NORTH);
            break;
    }
}

// --------------------------------------
// Recalculate Flood Fill Distances
// --------------------------------------
void recalculate() {
    queueStart = 0;
    queueEnd = 0;

    // Reset distances
    for (int j = 0; j < 16; j++)
        for (int i = 0; i < 16; i++)
            Manhattans[i][j] = -1;

    if (goToCenter) {
        Manhattans[7][7] = 0;
        Manhattans[7][8] = 0;
        Manhattans[8][7] = 0;
        Manhattans[8][8] = 0;
        insertQueue(newCell(7, 7));
        insertQueue(newCell(7, 8));
        insertQueue(newCell(8, 7));
        insertQueue(newCell(8, 8));
    } else {
        Manhattans[15][0] = 0;
        insertQueue(newCell(15, 0));
    }

    // BFS Flood Fill
    while (queueStart != queueEnd) {
        struct Cell* currElement = queueFront();
        int currRow = currElement->row;
        int currCol = currElement->col;

        // North
        if (currRow > 0 && horzWall[currRow][currCol] != 1 && Manhattans[currRow - 1][currCol] == -1) {
            Manhattans[currRow - 1][currCol] = Manhattans[currRow][currCol] + 1;
            insertQueue(newCell(currRow - 1, currCol));
        }
        // East
        if (currCol < 15 && vertWall[currRow][currCol + 1] != 1 && Manhattans[currRow][currCol + 1] == -1) {
            Manhattans[currRow][currCol + 1] = Manhattans[currRow][currCol] + 1;
            insertQueue(newCell(currRow, currCol + 1));
        }
        // South
        if (currRow < 15 && horzWall[currRow + 1][currCol] != 1 && Manhattans[currRow + 1][currCol] == -1) {
            Manhattans[currRow + 1][currCol] = Manhattans[currRow][currCol] + 1;
            insertQueue(newCell(currRow + 1, currCol));
        }
        // West
        if (currCol > 0 && vertWall[currRow][currCol] != 1 && Manhattans[currRow][currCol - 1] == -1) {
            Manhattans[currRow][currCol - 1] = Manhattans[currRow][currCol] + 1;
            insertQueue(newCell(currRow, currCol - 1));
        }

        popQueueFront();
    }
}

// --------------------------------------
// Movement Helpers
// --------------------------------------
void moveForward() {
    API_moveForward();
    switch (currHead) {
        case NORTH: currPos->row--; break;
        case EAST:  currPos->col++; break;
        case SOUTH: currPos->row++; break;
        case WEST:  currPos->col--; break;
    }
}

void turnLeft() {
    API_turnLeft();
    currHead = (currHead + 3) % 4;
}

void turnRight() {
    API_turnRight();
    currHead = (currHead + 1) % 4;
}

void turnAround() {
    API_turnLeft();
    API_turnLeft();
    currHead = (currHead + 2) % 4;
}

// --------------------------------------
// Decide and Move to Lowest Neighbor
// --------------------------------------
void moveToLowestNeighbor() {
    int r = currPos->row;
    int c = currPos->col;
    int minVal = 9999;
    int nextDir = -1;

    // NORTH
    if (r > 0 && horzWall[r][c] != 1 && Manhattans[r - 1][c] < minVal) {
        minVal = Manhattans[r - 1][c];
        nextDir = NORTH;
    }
    // EAST
    if (c < 15 && vertWall[r][c + 1] != 1 && Manhattans[r][c + 1] < minVal) {
        minVal = Manhattans[r][c + 1];
        nextDir = EAST;
    }
    // SOUTH
    if (r < 15 && horzWall[r + 1][c] != 1 && Manhattans[r + 1][c] < minVal) {
        minVal = Manhattans[r + 1][c];
        nextDir = SOUTH;
    }
    // WEST
    if (c > 0 && vertWall[r][c] != 1 && Manhattans[r][c - 1] < minVal) {
        minVal = Manhattans[r][c - 1];
        nextDir = WEST;
    }

    if (nextDir == -1) return;

    int diff = (nextDir - currHead + 4) % 4;
    if (diff == 1) turnRight();
    else if (diff == 2) turnAround();
    else if (diff == 3) turnLeft();

    moveForward();
}

// --------------------------------------
// Main Solver
// --------------------------------------
void solver_loop() {
    if (!initialized) {
        initElements();
        recalculate();
        initialized = 1;
    }

    while (1) {
        detectWalls();
        recalculate();
        displayManhatttans();
        moveToLowestNeighbor();

        // Stop if reached center
        if (goToCenter &&
            ((currPos->row == 7 && currPos->col == 7) ||
             (currPos->row == 7 && currPos->col == 8) ||
             (currPos->row == 8 && currPos->col == 7) ||
             (currPos->row == 8 && currPos->col == 8))) {
            debug_log("Reached Center!");
            goToCenter = 0;
            recalculate();  // Return to start next
        }

        API_setColor(currPos->col, 15 - currPos->row, 'G');
    }
}

