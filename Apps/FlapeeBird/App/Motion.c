#include "Motion.h"
#include <math.h>

Motion motionStart(double floorY, double ceiling) {
    if (!isfinite(floorY) || floorY >= 0 || !isfinite(ceiling) || ceiling <= 0) {
        floorY = -0.6;
        ceiling = 8.0/9;
    }
    return (Motion){.state = {.x = -0.24, .width = .15, .floorY = floorY, .ceiling = ceiling}};
}

void motionReset(Motion *m) {
    *m = motionStart(m->state.floorY, m->state.ceiling);
}

Flight motionRead(const Motion *m) { return m->state; }

void motionFlap(Motion *m) {
    m->state.velocity = 1;
    m->state.flaps++;
}

static int consumeSteps(Motion *m, double seconds) {
    if (!isfinite(seconds) || seconds <= 0) return 0;
    m->remainder += fmin(seconds, .25) * MotionHz;
    int steps = (int)(m->remainder + 1e-9);
    m->remainder -= steps;
    return steps;
}

static void flightTick(Flight *s) {
    s->velocity -= 3.0 / MotionHz;
    s->y = fmin(s->ceiling, s->y + s->velocity / MotionHz);
    if (s->y <= s->floorY) {
        s->y = s->floorY;
        s->velocity = 0;
    }
    s->ticks++;
}

void motionAdvance(Motion *m, double seconds) {
    int steps = consumeSteps(m, seconds);
    while (steps-- > 0) flightTick(&m->state);
}

// GBDemoLevel uses two stages. The last stage repeats indefinitely.
enum { EasyLength = 10 };

static double draw(Course *c) {
    c->seed = 1664525u * c->seed + 1013904223u;
    return c->seed / 4294967296.;
}

// SetRandomizedSelector rounds and caps draws, then takes the last unused item.
static int pipeArt(Course *c) {
    if (c->usedArt == 15) c->usedArt = 0;
    int index;
    if (__builtin_popcount(c->usedArt) == 3) {
        index = __builtin_ctz(15u ^ c->usedArt);
    } else {
        do {
            index = (int)(draw(c)*4 + .5);
            if (index == 4) index = 3;
        } while (c->usedArt & (1u << index));
    }
    c->usedArt |= 1u << index;
    return index;
}

static void generate(Course *c, Gate *g) {
    if (!c->remaining) {
        c->direction *= -1;
        c->remaining = 3 + (int)(3*draw(c));
    }
    c->remaining--;
    double jitter = .1*draw(c);
    if (draw(c) >= .5) jitter = -jitter;
    double y = c->lastY + jitter + c->direction*.2*draw(c);
    double gap = c->stage == 1 ? .45 : .3 + .1*draw(c);
    c->lastY = fmax(.08 + gap/2, fmin(1.32 - gap/2, y));
    c->cursor += c->stage == 1 ? .9 : .6;
    *g = (Gate){.x=c->cursor, .center=c->lastY+c->motion.state.floorY, .gap=gap};
    g->top = pipeArt(c);
    g->bottom = pipeArt(c);
    c->generated++;
}

Course courseStart(uint32_t seed) {
    Course c = {.motion = motionStart(-.6, 8./9), .seed = seed,
                .width = .30, .stage = 1, .cursor = 1.9 - .5};
    c.direction = draw(&c) < .5 ? -1 : 1;
    return c;
}

Gate courseGate(const Course *c, int index) {
    return index >= 0 && index < GateCount ? c->gates[index] : (Gate){0};
}

void courseTap(Course *c) {
    if (c->phase == CourseOver) *c = courseStart(c->seed);
    c->phase = CoursePlaying;
    motionFlap(&c->motion);
}

static void courseTick(Course *c) {
    Flight *s = &c->motion.state;
    flightTick(s);
    // Centered coordinates. Java advances the cursor by one interval before placement.
    c->cursor -= .4 / MotionHz;
    int touching = 0;
    for (int i = 0; i < GateCount; ++i) {
        Gate *g = &c->gates[i];
        if (g->gap && (g->x -= .4 / MotionHz) < -.5 - c->width/2)
            *g = (Gate){0};
        if (!g->gap && c->cursor <= .5 + c->width/2 + 1e-12 &&
            (c->stage == 2 || c->generated < EasyLength))
            generate(c, g);
        if (!g->gap) continue;
        if (fabs(g->x - s->x) <= (c->width + s->width)/2 - .06 &&
            fabs(g->center - s->y) + s->width/2 >= g->gap/2)
            touching = 1;
    }
    c->contact = touching ? c->contact + 1 : 0;
    if (s->y <= s->floorY || c->contact > .05 * MotionHz) {
        c->phase = CourseOver;
        s->velocity = 0;
        return;
    }
    for (int i = 0; i < GateCount; ++i) {
        Gate *g = &c->gates[i];
        if (g->gap && !g->passed && g->x < s->x - 1e-12) {
            g->passed = 1;
            c->score++;
            if (c->score == EasyLength) {
                c->stage = 2;
                c->generated = 0;
                c->cursor = 1.0; // screen right + stageStartX
            }
        }
    }
}

void courseAdvance(Course *c, double seconds) {
    if (c->phase != CoursePlaying) return;
    int steps = consumeSteps(&c->motion, seconds);
    while (steps-- > 0 && c->phase == CoursePlaying) courseTick(c);
}
