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

enum { CourseReady, CoursePlaying, CourseOver, CourseChance, GateCount = 8 };
typedef struct { double x, center, gap; int passed, top, bottom; } Gate;
typedef struct {
    Motion motion;
    Gate gates[GateCount];
    double width, cursor, lastY;
    int stage, generated, direction, remaining;
    unsigned usedArt;
    uint32_t seed;
    int phase, contact, score;
    int ability, age, recharge, chance;
    int royale, priorBest, won, priceIndex[2], celebrated;
} Course;
Course courseStart(uint32_t seed);
Gate courseGate(const Course *c, int index);
void courseTap(Course *c);
void courseAdvance(Course *c, double seconds);
Course royaleStart(uint32_t seed, int priorBest, int celebrated);
enum { Jetstream, Revival };
int actionPrice(const Course *c, int action);
void advancePrice(Course *c, int action);
void courseAutopilot(Course *c, double seconds);

enum { Manual, Boost, Clearance, Recovery };
int courseBoost(Course *c);
int courseRevive(Course *c);
void courseDie(Course *c);
