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

// GBNormalLevel. Zero terminates each sequence. Only successful actions
// will call advancePrice once execution is integrated.
static const int prices[3][2][7] = {
    {{20,40,60,100}, {10,20,40,60,80,100}},
    {{30,40,60,100}, {20,40,60,80,100}},
    {{40,60,100}, {40,60,80,100}}
};

int actionPrice(const Course *c, int action) {
    if (!c->royale || (unsigned)action > Revival) return 0;
    return prices[c->stage-1][action][c->priceIndex[action]];
}

void advancePrice(Course *c, int action) {
    if (actionPrice(c, action) && prices[c->stage-1][action][c->priceIndex[action]+1])
        c->priceIndex[action]++;
}

static void nextStage(Course *c) {
    int previous[] = {actionPrice(c, Jetstream), actionPrice(c, Revival)};
    c->stage++;
    c->generated = 0;
    c->cursor = 1.0;
    for (int a = Jetstream; a <= Revival; a++) {
        c->priceIndex[a] = 0;
        while (actionPrice(c, a) < previous[a]) advancePrice(c, a);
    }
}

static void generate(Course *c, Gate *g) {
    if (!c->remaining) {
        c->direction *= -1;
        c->remaining = 3 + (int)(3*draw(c));
    }
    c->remaining--;
    double jitter = (c->stage == 3 ? .05 : .1)*draw(c);
    if (draw(c) >= .5) jitter = -jitter;
    double y = c->lastY + jitter + c->direction*(c->stage == 3 ? .05 : .2)*draw(c);
    double gap;
    if (c->royale)
        gap = c->stage == 1 ? .50 + .10*draw(c) :
              c->stage == 2 ? .30 + .20*draw(c) : .35;
    else gap = c->stage == 1 ? .45 : .3 + .1*draw(c);
    c->lastY = fmax(.08 + gap/2, fmin(1.32 - gap/2, y));
    c->cursor += c->stage == 1 ? .9 : c->stage == 2 ? .6 : .3;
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

Course royaleStart(uint32_t seed, int priorBest, int celebrated) {
    Course c = courseStart(seed);
    c.royale = 1;
    c.priorBest = priorBest;
    c.celebrated = celebrated;
    return c;
}

Gate courseGate(const Course *c, int index) {
    return index >= 0 && index < GateCount ? c->gates[index] : (Gate){0};
}

void courseTap(Course *c) {
    if (c->phase == CourseOver) {
        int best = c->priorBest > c->score ? c->priorBest : c->score;
        *c = c->royale ? royaleStart(c->seed, best, c->celebrated || c->won) : courseStart(c->seed);
    }
    if (c->phase == CourseChance || c->ability) return;
    if (c->phase == CourseReady && c->recharge) c->recharge = 1;
    c->phase = CoursePlaying;
    motionFlap(&c->motion);
}

static void courseTick(Course *c, int automatic) {
    Flight *s = &c->motion.state;
    flightTick(s);
    // Centered coordinates. Java advances the cursor by one interval before placement.
    c->cursor -= .4 / MotionHz;
    int limit = c->royale ? (c->stage == 1 ? 5 : 10) : EasyLength;
    int finalStage = c->royale ? 3 : 2;
    int capacity = c->royale ? GateCount : 4;
    if (!automatic && c->royale && c->stage < finalStage && c->generated >= limit)
        c->cursor = 1.0;
    int touching = 0;
    for (int i = 0; i < capacity; ++i) {
        Gate *g = &c->gates[i];
        if (g->gap && (g->x -= .4 / MotionHz) < -.5 - c->width/2)
            *g = (Gate){0};
        if (c->ability != Clearance && c->ability != Recovery && !g->gap && c->cursor <= .5 + c->width/2 + 1e-12 &&
            (automatic || c->stage == finalStage || c->generated < limit))
            generate(c, g);
        if (!g->gap) continue;
        if (fabs(g->x - s->x) <= (c->width + s->width)/2 - .06 &&
            fabs(g->center - s->y) + s->width/2 >= g->gap/2)
            touching = 1;
    }
    if (automatic || c->ability == Recovery) return;
    c->contact = !c->ability && touching ? c->contact + 1 : 0;
    if (!c->ability && (s->y <= s->floorY || c->contact > .05 * MotionHz)) {
        c->phase = CourseOver;
        if (!c->royale) { s->velocity = 0; return; }
        c->phase = CourseChance;
        c->chance = 0;
        s->velocity = s->velocity > 0 ? -s->velocity : 1.4;
    }
    for (int i = 0; i < capacity; ++i) {
        Gate *g = &c->gates[i];
        if (g->gap && !g->passed && g->x < s->x - 1e-12) {
            g->passed = 1;
            c->score++;
            if (c->royale && !c->celebrated && c->score > 34 && c->score > c->priorBest) {
                c->won = 1;
                c->ability = c->recharge = 0;
                c->phase = CourseOver;
                return;
            }
            if (c->royale ? (c->score == 5 || c->score == 15) : c->score == EasyLength) {
                nextStage(c);
            }
        }
    }
}

static void steer(Course *c) {
    Flight *s = &c->motion.state;
    double target = 0, nearest = INFINITY;
    for (int i = 0; i < GateCount; i++) {
        Gate g = c->gates[i];
        if (g.gap && g.x > s->x - (s->width+c->width)/2 && g.x < nearest) {
            nearest = g.x;
            double rise = 1./6 + s->width/2;
            target = g.center - g.gap/2 + s->width/2 + fmax(0, g.gap-rise)/2;
        }
    }
    if (s->y < target) motionFlap(&c->motion);
}

int courseBoost(Course *c) {
    if (!c->royale || c->phase != CoursePlaying || c->ability || c->recharge) return 0;
    advancePrice(c, Jetstream);
    c->ability = Boost;
    c->age = c->contact = 0;
    c->recharge = -1;
    return 1;
}

int courseRevive(Course *c) {
    if (c->phase != CourseChance) return 0;
    advancePrice(c, Revival);
    c->phase = CoursePlaying;
    c->ability = Recovery;
    c->chance = c->contact = c->age = 0;
    c->motion.state.velocity = 0;
    c->generated = c->score - (c->stage == 1 ? 0 : c->stage == 2 ? 5 : 15);
    return 1;
}

void courseDie(Course *c) {
    if (c->phase == CourseChance) c->phase = CourseOver;
}

static int emptyCourse(const Course *c) {
    for (int i=0; i<GateCount; i++) if (c->gates[i].gap) return 0;
    return 1;
}

void courseAdvance(Course *c, double seconds) {
    if (c->phase == CourseReady && c->recharge > 0) {
        c->recharge += consumeSteps(&c->motion, seconds);
        if (c->recharge > 10*MotionHz+1) c->recharge = 0;
        return;
    }
    if (c->phase != CoursePlaying && c->phase != CourseChance) return;
    int steps = consumeSteps(&c->motion, seconds);
    while (steps-- > 0) {
        int rate = c->ability ? 2 : 1;
        for (int i=0; i<rate; i++) {
            if (c->recharge > 0 && ++c->recharge > 10*MotionHz+1) c->recharge = 0;
            if (c->phase == CourseChance) {
                // Death physics continue while camera ticks stay frozen.
                flightTick(&c->motion.state);
                c->motion.state.ticks--;
                if (++c->chance > 5*MotionHz) { courseDie(c); return; }
                continue;
            }
            if (c->ability && ++c->age > 10*MotionHz && c->ability == Boost)
                c->ability = Clearance;
            if (c->ability == Clearance || c->ability == Recovery) {
                c->cursor = 1.4;
                if (emptyCourse(c) && (c->ability == Clearance || c->motion.state.y >= 0)) {
                    if (c->ability == Recovery) c->motion.state.velocity = 0;
                    c->phase = CourseReady;
                    c->ability = Manual;
                    return;
                }
            }
            courseTick(c, 0);
            if (c->phase == CourseOver) return;
            if (c->ability) steer(c);
        }
    }
}

// FlapeeBirdScreen.update: aim for the nearest opening still overlapping the bird.
// Automatic flight advances scenery and physics without contact or score events.
void courseAutopilot(Course *c, double seconds) {
    if (!c->royale || (!c->won && c->phase != CourseReady)) return;
    int steps = consumeSteps(&c->motion, seconds);
    while (steps-- > 0) {
        courseTick(c, 1);
        steer(c);
    }
}
