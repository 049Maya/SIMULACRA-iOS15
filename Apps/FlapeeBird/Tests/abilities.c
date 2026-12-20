#include "Motion.h"
#include <assert.h>
#include <stdio.h>

static void ticks(Course *c, int n) {
    while (n--) courseAdvance(c, 1./60);
}

int main(void) {
    Course c = courseStart(33);
    courseTap(&c);
    assert(!courseBoost(&c) && !courseRevive(&c));
    c = royaleStart(33,0,0);
    assert(!courseBoost(&c));
    courseTap(&c);
    assert(courseBoost(&c) && !courseBoost(&c));
    assert(actionPrice(&c,Jetstream)==40 && actionPrice(&c,Revival)==10);
    courseTap(&c);
    assert(c.motion.state.flaps==1);
    ticks(&c,300);
    assert(c.ability==Boost && c.motion.state.ticks==600 && c.score==2);
    int generated=c.generated;
    ticks(&c,1);
    assert(c.ability==Clearance);
    ticks(&c,300);
    assert(c.phase==CourseReady && c.score==generated && c.score>2 && !courseBoost(&c));
    courseTap(&c);
    for(int i=0;i<600;i++) {
        c.motion.state.y=0;
        c.motion.state.velocity=0;
        for(int j=0;j<GateCount;j++) c.gates[j].center=0;
        ticks(&c,1);
    }
    assert(c.phase==CoursePlaying && !courseBoost(&c));
    ticks(&c,1);
    assert(courseBoost(&c));
    c=royaleStart(34,0,0);
    courseTap(&c);
    c.stage=2; c.score=8;
    for(int i=0;i<8;i++) {
        c.motion.state.y=-.6;
        c.motion.state.velocity=-1;
        c.gates[0]=(Gate){.gap=.4,.x=.2};
        ticks(&c,1);
        assert(c.phase==CourseChance && !courseBoost(&c));
        uint64_t camera=c.motion.state.ticks;
        ticks(&c,300);
        assert(c.phase==CourseChance && c.motion.state.ticks==camera);
        Course expired=c;
        ticks(&expired,1);
        assert(expired.phase==CourseOver && !courseRevive(&expired));
        Course die=c;
        courseDie(&die);
        assert(die.phase==CourseOver && !courseRevive(&die));
        double y=c.motion.state.y;
        assert(courseRevive(&c) && !courseRevive(&c));
        assert(c.motion.state.y==y && !c.motion.state.velocity && c.generated==3);
        ticks(&c,1);
        assert(c.ability==Recovery && c.motion.state.ticks==camera+2);
        ticks(&c,150);
        assert(c.phase==CourseReady && c.motion.state.y>=0 && !c.motion.state.velocity);
        assert(c.score==8 && c.stage==2 && c.generated==3);
        courseTap(&c);
    }
    assert(actionPrice(&c,Revival)==100);
    c.stage=3; c.score=34;
    c.gates[0]=(Gate){.gap=.35,.center=.6,.x=-.24};
    assert(courseBoost(&c));
    ticks(&c,1);
    assert(c.won && c.score==35 && !c.ability && !courseRevive(&c));
    c=royaleStart(34,40,1);
    courseTap(&c);
    c.stage=3; c.score=40;
    c.gates[0]=(Gate){.gap=.35,.center=.6,.x=-.24};
    assert(courseBoost(&c));
    ticks(&c,1);
    assert(!c.won && c.score==41 && c.ability==Boost);
    ticks(&c,600);
    assert(c.phase==CourseReady && c.score>41);
    int record=c.score;
    courseTap(&c);
    c.motion.state.y=-.6;
    c.motion.state.velocity=-1;
    ticks(&c,1);
    assert(c.phase==CourseChance && courseRevive(&c));
    ticks(&c,150);
    assert(c.phase==CourseReady && c.score==record && !c.won);
    puts("abilities passed");
}
