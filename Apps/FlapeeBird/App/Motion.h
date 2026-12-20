#pragma once
#include <stdint.h>
typedef struct {
    double x, y, velocity, width, floorY, ceiling;
    uint64_t ticks, flaps;
} Flight;
typedef struct { Flight state; double remainder; } Motion;
enum { MotionHz = 60 };
Motion motionStart(double floorY, double ceiling);
void motionReset(Motion *m);
void motionFlap(Motion *m);
void motionAdvance(Motion *m, double seconds);
Flight motionRead(const Motion *m);

enum { CourseReady, CoursePlaying, CourseOver, GateCount = 4 };
typedef struct { double x, center, gap; int passed, top, bottom; } Gate;
typedef struct {
    Motion motion;
    Gate gates[GateCount];
    double width, cursor, lastY;
    int stage, generated, direction, remaining;
    unsigned usedArt;
    uint32_t seed;
    int phase, contact, score;
} Course;
Course courseStart(uint32_t seed);
Gate courseGate(const Course *c, int index);
void courseTap(Course *c);
void courseAdvance(Course *c, double seconds);
